// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get pendingWithdrawalBannerLabel => 'プライバシーのお知らせ';

  @override
  String get pendingWithdrawalBannerClosed => '安全のため、一部の許可をオフにしました。';

  @override
  String get pendingWithdrawalBannerLoopStopped =>
      '一部の許可のオフ処理を完了できなかったため、再試行を停止しました。';

  @override
  String get pendingWithdrawalBannerOk => 'OK';

  @override
  String get pendingWithdrawalBannerReopen => '許可を再度オンにする';

  @override
  String get bloodCatalogRangeTitle => 'この範囲について';

  @override
  String get bloodCatalogRangeBody =>
      'ここに示すのはカタログの範囲であり、ご自身の検査報告書の基準範囲ではありません。報告書に記載された単位と基準範囲を確認してください。';

  @override
  String get bloodCatalogReviewTitle => '検査結果を確認';

  @override
  String get bloodCatalogReviewBody =>
      '値がこの範囲内か範囲外かだけでは、病気の診断や除外はできません。資格を持つ医療専門家に結果をご相談ください。';

  @override
  String get bloodCatalogUrgentNotice =>
      'この画面では緊急性を判断できません。緊急の症状がある場合は、速やかに医療機関を受診してください。';

  @override
  String get lifeGratitudeGuidance => '空欄があってもかまいません。準備ができたら保存してください。';

  @override
  String get lifeBreathingGuidance => 'リズムを選び、タイマーに合わせてください。いつでも一時停止できます。';

  @override
  String get settingsMentorSampleLabel => '話し方の例';

  @override
  String get settingsMentorCalmSample1 => '今日できそうな小さな一歩を選びましょう。';

  @override
  String get settingsMentorCalmSample2 => '計画をあきらめずに、内容を調整することもできます。';

  @override
  String get settingsMentorToughSample1 => '次にすることと、いつ実行するかを決めましょう。';

  @override
  String get settingsMentorToughSample2 => '何を、いつ、どこでするか、具体的に決めましょう。';

  @override
  String get settingsMentorStoicSample1 => '今日、自分が働きかけられることに目を向けましょう。';

  @override
  String get settingsMentorStoicSample2 => '自分で決められる、次の一歩に立ち返りましょう。';

  @override
  String get settingsMemoryCategoryEmpty => 'このカテゴリにはまだメモがありません。';

  @override
  String get settingsMemoryEmpty =>
      'まだメモがありません。上からメモを追加して、好みや覚えておきたいことを残しましょう。';

  @override
  String get settingsMemoryExamples => '例：「運動は朝にしたい」「静かな部屋のほうが勉強に集中できる」。';

  @override
  String settingsMemoryAddedOn(String date) {
    return '追加日：$date';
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
    return '睡眠指標の計算方法\n\n1) 床上時間（TIB）\n   = 起床時刻 − 就床時刻\n   = $wakeTime − $bedTime\n   = $tibMinutes分（$tibHours時間）\n\n2) 総睡眠時間（TST）\n   = TIB − SOL − WASO\n   = $tibMinutes − $solMinutes − $wasoMinutes\n   = $tstMinutes分（$tstHours時間）\n\n3) 睡眠効率（SE%）\n   = (TST / TIB) × 100\n   = ($tstMinutes / $tibMinutes) × 100\n   = $efficiencyPercent%\n\n用語\n  SOL = 入眠潜時（眠りにつくまでの時間）\n  WASO = 入眠後覚醒時間（夜間に目覚めていた時間）\n\n参考：Buysse et al. PSQI 1989; AASM Standards\n';
  }

  @override
  String get routinesSuggestMindHeadline => '07:00 — 一日の始まりに試してみましょう';

  @override
  String get routinesSuggestMindRationale => '朝の予定に合う、静かな時間を選んでみましょう。';

  @override
  String get routinesSuggestSleepHeadline => '22:00 — 就寝の1時間前';

  @override
  String get routinesSuggestSleepRationale => '自分に合う、就寝前の決まった時間を選びましょう。';

  @override
  String get routinesSuggestMovementHeadline => '17:30 — 夕方';

  @override
  String get routinesSuggestMovementRationale => 'この時間を試し、予定に合わせて調整しましょう。';

  @override
  String get routinesSuggestNutritionHeadline => '08:00 — 朝食と一緒に';

  @override
  String get routinesSuggestNutritionRationale => '朝食を習慣のきっかけにしましょう。';

  @override
  String get routinesSuggestFocusHeadline => '09:30 — 朝の集中時間';

  @override
  String get routinesSuggestFocusRationale => '一日の予定に合う集中時間を確保しましょう。';

  @override
  String get rutinStringsRoutinesTitle => 'マイルーティン';

  @override
  String get rutinStringsRoutineScreenTitle => 'ルーティン';

  @override
  String get rutinStringsRoutinesTodayLabel => '今日';

  @override
  String get rutinStringsRoutinesTodayCaption => '件のルーティンを完了';

  @override
  String get rutinStringsRoutinesTodayNoRoutine => '今日のルーティンはありません';

  @override
  String get rutinStringsRoutineDoneToday => '今日は完了';

  @override
  String get rutinStringsRoutineWaitingToday => '今日は未完了';

  @override
  String rutinStringsRoutineLast7(String pct) {
    return '直近7日 $pct';
  }

  @override
  String get rutinStringsRoutineMarkDone => '今日を完了にする';

  @override
  String rutinStringsRoutineMarkDoneFor(String name) {
    return '$nameを今日完了にする';
  }

  @override
  String get rutinStringsRoutineMarkedDone => '完了しました';

  @override
  String get rutinStringsRoutinesInsightsLink => 'ルーティンのインサイト';

  @override
  String get rutinStringsRoutinesEmptyTitle => 'ルーティンはまだありません';

  @override
  String get rutinStringsRoutinesEmptyBody =>
      '保存されたルーティンはありません。ルーティンができると、ここに表示されます。';

  @override
  String get rutinStringsRoutinesCountSuffix => '件のルーティン';

  @override
  String get rutinStringsInsightsTitle => 'ルーティンのインサイト';

  @override
  String get rutinStringsInsightsConsistency => '継続度';

  @override
  String get rutinStringsInsightsConsistencyCaption => '直近30日、ルーティンごとの平均';

  @override
  String get rutinStringsInsightsStatActive => '有効なルーティン';

  @override
  String get rutinStringsInsightsStatLast30 => '直近30日';

  @override
  String get rutinStringsInsightsStatTotal => '合計';

  @override
  String rutinStringsInsightTop(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '直近30日でいちばん多く完了したルーティン：$name（$_temp0日）。';
  }

  @override
  String rutinStringsInsightWeekday(String day) {
    return 'いちばん多く完了した曜日：$day。';
  }

  @override
  String get rutinStringsInsightsModulesTitle => '分野別';

  @override
  String rutinStringsInsightsModuleValue(int count, String pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '完了 $_temp0件 · $pct';
  }

  @override
  String get rutinStringsInsightsHealthTitle => '健康データ';

  @override
  String get rutinStringsRoutineStreakCaption => '日連続';

  @override
  String get rutinStringsRoutineLongest => '最長';

  @override
  String get rutinStringsRoutineStrength => '習慣の強さ';

  @override
  String get rutinStringsRoutineLast30 => '直近30日';

  @override
  String rutinStringsRoutineDaysShort(int n) {
    return '$n日';
  }

  @override
  String get rutinStringsRoutineFreezeNote => '猶予日を使ったので、連続記録は続いています。';

  @override
  String get rutinStringsRoutineTodayTitle => '今日';

  @override
  String get rutinStringsRoutineDetailsTitle => '詳細';

  @override
  String get rutinStringsRoutineKvArea => '分野';

  @override
  String get rutinStringsRoutineKvFrequency => '頻度';

  @override
  String get rutinStringsRoutineKvStreakType => '連続記録の種類';

  @override
  String get rutinStringsRoutineKvCritical => '重要';

  @override
  String get rutinStringsRoutineKvReminder => 'リマインダー';

  @override
  String get rutinStringsRoutineKvTracking => '記録方法';

  @override
  String get rutinStringsRoutineKvIdentity => 'アイデンティティ宣言';

  @override
  String get rutinStringsRoutineKvTemplate => 'テンプレートの出どころ';

  @override
  String get rutinStringsRoutineYes => 'はい';

  @override
  String get rutinStringsHeatmapTitle => '直近12週間';

  @override
  String get rutinStringsHeatmapLegendDone => '完了';

  @override
  String get rutinStringsHeatmapLegendSkipped => 'スキップ';

  @override
  String get rutinStringsHeatmapLegendNone => '記録なし';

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
    return '直近12週間：$_temp0日完了、$_temp1日スキップ。';
  }

  @override
  String get rutinStringsHeatmapStateDone => '完了';

  @override
  String get rutinStringsHeatmapStateSkipped => 'スキップ';

  @override
  String get rutinStringsHeatmapStateNone => '記録なし';

  @override
  String get rutinStringsWeeklyTitle => '週ごとの完了数';

  @override
  String rutinStringsWeeklyChartLabel(String list) {
    return '週ごとの完了日数：$list';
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
    return '12週間で合計$_temp0日完了。最も多かった週：$_temp1日。';
  }

  @override
  String get rutinStringsWeeklyEmpty => 'この期間に完了した日はありません。';

  @override
  String get rutinStringsRoutineNotesTitle => 'メモ';

  @override
  String get routinesSuggestFinanceWeeklyHeadline => '日曜20:00 — 一週間の振り返り';

  @override
  String get routinesSuggestFinanceWeeklyRationale =>
      '毎週、お金の使い方を振り返る時間を設けましょう。';

  @override
  String get routinesSuggestHealthFallbackHeadline => '07:30を試してみましょう';

  @override
  String get routinesSuggestHealthFallbackRationale =>
      '一日の予定に合う、決まった時間を選びましょう。';

  @override
  String get routinesSuggestFinanceFallbackHeadline => '週に一度の振り返りを検討しましょう';

  @override
  String get routinesSuggestFinanceFallbackRationale =>
      '週ごとの予定を試し、必要に応じて調整しましょう。';

  @override
  String get routinesSuggestEducationFallbackHeadline => '09:00 — 朝の集中時間';

  @override
  String get routinesSuggestEducationFallbackRationale => '予定に合う勉強の時間を選びましょう。';

  @override
  String get financeMerchantLabel => '支払先';

  @override
  String get lifeJournalTemplatesSub => '感謝、ストア哲学、モーニングページ';

  @override
  String get brainInsightsRecordedData => '記録済みのデータ';

  @override
  String get nightThemeSystem => 'システム設定';

  @override
  String get nightThemeLight => 'ライト';

  @override
  String get nightThemeDark => 'ダーク';

  @override
  String get nightThemeHelp => 'システム設定を選ぶと、端末の外観設定に従います。';

  @override
  String get ageGateTitle => 'はじめる前に';

  @override
  String get ageGateIntro => '生まれた年と月を教えてください。保存するのはこの確認の結果だけで、生年月日は保存しません。';

  @override
  String get ageGateYearLabel => '生まれた年';

  @override
  String get ageGateMonthLabel => '生まれた月';

  @override
  String get ageGateContinue => '続ける';

  @override
  String get ageGateLockedTitle => '現在、LifeOSはご利用いただけません';

  @override
  String get ageGateLockedBody =>
      '正直にお答えいただきありがとうございます。LifeOSは成人向けのため、アプリを開くことができません。この端末のデータは何も削除されておらず、いつでもデータを書き出せます。';

  @override
  String get ageGateExportData => 'データを書き出す';

  @override
  String get health => '健康';

  @override
  String get finance => '家計';

  @override
  String get education => '学習';

  @override
  String get life => '暮らし';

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
  String get journal => '日記';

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
  String get loading => '読み込み中…';

  @override
  String get error => 'エラー';

  @override
  String get success => '完了';

  @override
  String get retry => '再試行';

  @override
  String get version => 'バージョン';

  @override
  String get calories => 'カロリー';

  @override
  String get protein => 'たんぱく質';

  @override
  String get carbs => '炭水化物';

  @override
  String get fat => '脂質';

  @override
  String get fiber => '食物繊維';

  @override
  String get water => '水分';

  @override
  String get medicalDisclaimerTitle => '医療に関する免責事項';

  @override
  String get medicalDisclaimerBody =>
      'LifeOSは、個人の健康指標の記録を支援するためのツールです。診断、治療、医療上の助言を目的とするものではありません。アプリ内のデータや分析は、資格を持つ医療専門家の判断に代わるものではありません。\n\nLifeOSのデータだけを根拠に健康上の判断をしないでください。薬や治療の変更、新しい健康管理を始める前に、資格を持つ医療従事者にご相談ください。\n\n緊急時には、すぐに地域の緊急通報番号へ連絡してください。\n\nLifeOSを利用することにより、この免責事項に同意したものとみなされます。';

  @override
  String get medicalDisclaimerAcceptCheckbox => 'この免責事項を読み、同意します';

  @override
  String get medicalDisclaimerAcceptButton => '続ける';

  @override
  String get medicalDisclaimerCloseButton => '閉じる';

  @override
  String get close => '閉じる';

  @override
  String get restorePurchases => '購入を復元';

  @override
  String get restoreCompleted =>
      '購入の復元をリクエストしました。購入の確認後に利用権が反映されます。変化がない場合は、ストアで使用しているアカウントを確認してください。';

  @override
  String get subscriptionActivated => 'サブスクリプションが有効になりました。';

  @override
  String get addVehicle => '車両を追加';

  @override
  String get invalidNumber => '有効な数値を入力してください';

  @override
  String get biologicalAge => '生物学的年齢';

  @override
  String get brainTopBarLabel => 'Brain';

  @override
  String get brainCrossPatternsHero => '分野をまたぐパターン。';

  @override
  String get appFailureDetailsLabel => '詳細';

  @override
  String get brainAskSectionLabel => 'BRAINに質問';

  @override
  String get brainAskHelper => '自分の生活データをもとに質問してみましょう。例：「よく眠れた日は、何をしている？」';

  @override
  String get brainAskThinking => 'Brainが考えています…';

  @override
  String get brainAskButton => 'Brainに質問する';

  @override
  String get brainDisclaimerShort => '提案は情報提供のみを目的とし、診断や投資助言ではありません。';

  @override
  String get brainInsightsEmpty =>
      'まだパターンがありません。分析には、同じ日の気分と睡眠など、重なり合うデータが14日分以上必要です。十分なデータがあっても、パターンが見つかるとは限りません。';

  @override
  String get brainInsightsEmptyCta => 'テンプレートから始める';

  @override
  String get brainInsightActionCta => 'これをルーティンにする';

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
    return '$_temp0件の関連が見つかりました。うち$_temp1件は強い関連です。どれを見てみますか？';
  }

  @override
  String brainFilterAll(Object count) {
    return 'すべて · $count';
  }

  @override
  String brainFilterStrong(Object count) {
    return '強い関連 · $count';
  }

  @override
  String get brainNoStrongInFilter => 'この条件では、強い関連のあるパターンはありません。';

  @override
  String get brainCorrelationFootnote =>
      'パターンは相関を示します。強さ0.85以上は強い関連、0.60〜0.85は関連の可能性。共通の記録日が14日以上必要です。因果関係を示すものではなく、一緒に変化する傾向です。';

  @override
  String brainInsightSentencePositive(Object a, Object b) {
    return '「$a」が増えると、「$b」も増える傾向があります。';
  }

  @override
  String brainInsightSentenceNegative(Object a, Object b) {
    return '「$a」が増えると、「$b」は減る傾向があります。';
  }

  @override
  String get brainVerdictStrong => '強い関連';

  @override
  String get brainVerdictCandidate => '関連の可能性';

  @override
  String brainInsightDetailStats(int n, Object r) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '共通する$_temp0日間で測定（r = $r）。';
  }

  @override
  String brainInsightDetailRange(Object start, Object end) {
    return '期間：$start〜$end';
  }

  @override
  String get brainInsightNotCausation =>
      '相関であり、因果関係ではありません。注目する価値のある傾向であって、診断ではありません。';

  @override
  String get brainInsightConfHigh => '信頼度：高';

  @override
  String get brainInsightConfMedium => '信頼度：中';

  @override
  String get brainInsightConfLow => '信頼度：低';

  @override
  String get brainInsightConfUncertain => '不確実';

  @override
  String get periodSummaryTitle => '期間のまとめ';

  @override
  String get periodSummaryComputedNote => 'あなたの記録からこの端末で計算しました。';

  @override
  String get periodSummaryWeek => '今週';

  @override
  String get periodSummaryMonth => '今月';

  @override
  String get periodSummaryWeekSoFar => '今週のここまでを、先週の同じ期間と比べています。';

  @override
  String get periodSummaryMonthSoFar => '今月のここまでを、先月の同じ期間と比べています。';

  @override
  String get periodSummaryEmpty => 'この期間のこの分野には、まだ記録がありません。';

  @override
  String periodSummaryRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の記録',
      one: '1件の記録',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日間',
      one: '1日間',
    );
    return '$_temp0';
  }

  @override
  String periodSummaryMean(String mean, String min, String max) {
    return '平均 $mean（最低 $min、最高 $max）';
  }

  @override
  String periodSummarySingleValue(String value) {
    return '値は1つ：$value';
  }

  @override
  String periodSummaryAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '「なかった」と記録された$count件を0として集計',
      one: '「なかった」と記録された1件を0として集計',
    );
    return '$_temp0';
  }

  @override
  String get periodSummaryNoneThisPeriod => 'この期間の記録はありません';

  @override
  String periodSummaryPrevious(String records) {
    return '前の期間：$records';
  }

  @override
  String get periodSummaryNoPrevious => '前の期間に記録がないため、比較はしていません。';

  @override
  String periodSummaryMeanChange(String delta) {
    return '平均の差：$delta';
  }

  @override
  String get periodSummaryMeanSame => '平均は変わりません';

  @override
  String get periodSummaryMeanTooLittle => '平均を比べるには値が足りません。';

  @override
  String get periodSummaryMeanNotComparable => '平均を比べられませんでした。';

  @override
  String periodSummarySources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の記録',
      one: '1件の記録',
    );
    return '出典：$_temp0';
  }

  @override
  String periodSummarySourcesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ほか$count件の記録は表示していません',
      one: 'ほか1件の記録は表示していません',
    );
    return '$_temp0';
  }

  @override
  String get periodSummarySourceAbsent => 'なかった';

  @override
  String get periodSummaryHiddenNote => 'メモリー設定でカテゴリがオフになっている分野は、ここには表示されません。';

  @override
  String get periodSummaryNearZero => 'ほぼ0';

  @override
  String brainInsightConfDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0日分のデータ';
  }

  @override
  String brainInsightConfInsufficient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'データ不足（$_temp0日）— 関係は主張しません';
  }

  @override
  String get brainInsightConfNotCausationShort => '関係であり、原因ではありません';

  @override
  String brainInsightSentenceLaggedPositive(Object a, Object b) {
    return '「$a」が高かった翌日は、「$b」も高くなる傾向があります。';
  }

  @override
  String brainInsightSentenceLaggedNegative(Object a, Object b) {
    return '「$a」が高かった翌日は、「$b」が低くなる傾向があります。';
  }

  @override
  String brainInsightDetailInterval(Object low, Object high) {
    return 'r の95%範囲：$low〜$high。';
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
    return '「$a」が高い日（n=$highDays）：「$b」の平均 $highMean ・低い日（n=$lowDays）：$lowMean。';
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
    return '「$a」が高い日の翌日（n=$highDays）：「$b」の平均 $highMean ・低い日の翌日（n=$lowDays）：$lowMean。';
  }

  @override
  String brainInsightSentenceLaterPositive(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '「$a」が高かった日の$_temp0日後は、「$b」も高くなる傾向があります。';
  }

  @override
  String brainInsightSentenceLaterNegative(Object a, Object b, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '「$a」が高かった日の$_temp0日後は、「$b」が低くなる傾向があります。';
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
    return '「$a」が高い日の$_temp0日後（n=$highDays）：「$b」の平均 $highMean ・低い日の$days日後（n=$lowDays）：$lowMean。';
  }

  @override
  String brainInsightPendingNote(Object a, Object b, Object days) {
    return '「$a」×「$b」：共通の日がまだ足りません — あと必要な日数：$days。';
  }

  @override
  String get appLockTitle => 'LifeOS はロックされています';

  @override
  String get appLockSubtitle => '続けるにはロックを解除してください。';

  @override
  String get appLockUnlock => 'ロックを解除';

  @override
  String get appLockReason => 'データを表示するには LifeOS のロックを解除してください';

  @override
  String get appLockUnavailable =>
      'アプリロックを使うには、Face ID、Touch ID、指紋、またはデバイスのパスコードを設定してください。';

  @override
  String get appLockSettingTitle => 'アプリロック';

  @override
  String get appLockSettingSub =>
      'LifeOS を開くときに Face ID、指紋、またはデバイスのパスコードを求めます。';

  @override
  String get brainStreakForgivenessNote =>
      '一日休んでも習慣が途切れるわけではありません。研究では、一度休んでもそれまでの積み重ねが失われないことが示されています。続きから再開しましょう。';

  @override
  String get reengageChannelName => 'やさしい振り返り';

  @override
  String get reengageChannelDesc =>
      'あなたの分身が気づいたことを振り返る、たまのやさしいお誘いです。しつこく催促しません。';

  @override
  String get earlyWindowTitle => '2週目 — つまずきやすい時期';

  @override
  String get earlyWindowBody =>
      '習慣が定着するまで平均約66日かかり、特につまずきやすいのは2〜3週目です。一日休んでも、これまでの取り組みは無駄になりません。小さく続けていきましょう。';

  @override
  String get reengageTitle => '静かな一週間でも、大丈夫';

  @override
  String get reengageBody => 'あなたの分身が気づいたことを、2分だけ見てみませんか。記録を追加する必要はありません。';

  @override
  String get routinesTodayCompleteAction => '完了にする';

  @override
  String get routinesSkipToday => '今日は意識して休む';

  @override
  String get routinesSkipTodaySub => '継続日数や習慣の強さには影響しません。失敗ではなく、自分で選んだ休みです。';

  @override
  String routinesTodaySkippedSnack(Object name) {
    return '今日は$nameをお休みしました。継続日数はそのままです。';
  }

  @override
  String get todayFreshStartKicker => '新しいスタート';

  @override
  String get todayFreshStartWeek => '新しい週。小さなことを始める、よい機会です。';

  @override
  String get todayFreshStartMonth => '新しい月。小さなことを始める、よい機会です。';

  @override
  String get todayFreshStartCta => 'プログラムを見る';

  @override
  String get todayFreshStartDismiss => '今日はやめておく';

  @override
  String get routinesStrengthLabel => '習慣の強さ';

  @override
  String get routinesStrengthHint =>
      '最近の取り組みほど大きく反映されます。一度休むと少し下がりますが、ゼロには戻りません。';

  @override
  String get settingsRowYourDataTitle => 'データについて';

  @override
  String get settingsRowYourDataSub => '保存先、AIに送られる情報、同期される内容';

  @override
  String get yourDataTitle => 'あなたのデータ';

  @override
  String get yourDataHero => '端末に記録。手動入力はオフラインでも使えます。';

  @override
  String get yourDataWhereTitle => 'データの保存先';

  @override
  String get yourDataWhereBody =>
      'LifeOSはこの端末に記録を保存します。クラウド同期を有効にすると、対応する測定の記録がアカウントにも送信されます。保存データの保護は、プラットフォームと保存方式によって異なります。';

  @override
  String get yourDataAiTitle => 'AIに送られる情報';

  @override
  String get yourDataAiBody =>
      'オンラインAIに送られるのは、リクエストごとに別途表示され、承認したテキストのみです。必要な場合は、端末上の基準日も含まれます。承認画面には提供元とモデルが表示されます。保存済みの履歴、写真、音声が自動で添付されることはありません。手動の記録はAIなしでオフラインでも利用できます。';

  @override
  String get yourDataSyncTitle => '有効にした場合のみ同期される内容';

  @override
  String get yourDataSyncBody =>
      'ログイン済みのアカウントで有効にするまで、クラウド同期はオフです。対応する測定と記録が対象で、すべての領域の完全なバックアップではありません。同期や外部データソースを有効にする前に、プライバシーの詳細を確認してください。';

  @override
  String get yourDataProofTitle => '自分で確かめる';

  @override
  String get yourDataProofBody =>
      '手動の記録と利用可能な端末内分析は、オフラインで使えます。任意のオンラインAIには、インターネット接続、利用可能なサービス、そしてリクエストごとの送信テキストへの承認が必要です。クラウド同期は別の選択肢であり、AIが使えなくても手動入力は利用できます。';

  @override
  String get yourDataYoursTitle => 'データを持ち出す';

  @override
  String get yourDataBackupCta => 'データをバックアップ';

  @override
  String get yourDataPolicyCta => 'プライバシーポリシー';

  @override
  String get todayCaptureHint => '入力例：「コーヒー45、水500、8時間寝た」';

  @override
  String get todayCaptureVoiceStart => '一日を話す';

  @override
  String get todayCaptureVoiceStop => '停止してテキストを入力';

  @override
  String get todayCaptureVoiceUnavailable =>
      'このデバイスまたは言語では音声入力を使えません。入力で記録できます。';

  @override
  String todayCaptureSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0件の記録を保存しました';
  }

  @override
  String get captureSheetTitle => '読み取った内容';

  @override
  String get captureSheetUnknown => '読み取れなかったため保存されません';

  @override
  String get captureSheetUnknownLabel => '読み取れませんでした';

  @override
  String get captureSheetLowConfidence => '要確認';

  @override
  String get captureSheetEdit => '値を修正';

  @override
  String get captureSheetEditInvalid => 'この値はこの記録の種類に合いません。';

  @override
  String captureSheetApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0件の記録を追加';
  }

  @override
  String get captureSheetCancel => 'キャンセル';

  @override
  String get captureTypeExpense => '支出';

  @override
  String get captureTypeIncome => '収入';

  @override
  String get captureTypeWater => '水分';

  @override
  String get captureTypeSleep => '睡眠';

  @override
  String get captureTypeCaffeine => 'カフェイン';

  @override
  String get captureTypeWorkout => '運動';

  @override
  String get captureTypeSteps => '歩数';

  @override
  String get captureTypeMood => '気分';

  @override
  String get captureTypeBill => '請求書';

  @override
  String get captureTypeAppointment => '予約';

  @override
  String get captureTypeWarranty => '保証';

  @override
  String get captureTypeReceipt => 'レシート';

  @override
  String get captureSheetDateNeeded => '日付が必要';

  @override
  String get captureTwinTitle => '重複の可能性があります';

  @override
  String get captureTwinBody => 'とても似た記録がすでに保存されています。それでも追加しますか？';

  @override
  String get captureTwinAdd => 'それでも追加';

  @override
  String todayCaptureDuplicatesSkipped(Object count) {
    return '$count件は保存済みのためスキップしました';
  }

  @override
  String get financeDueTitle => '今回の予定';

  @override
  String get financeDueConfirm => '記録する';

  @override
  String get financeDueSkip => 'スキップ';

  @override
  String financeDueLoggedSnack(Object title) {
    return '$titleを記録しました';
  }

  @override
  String financeSubsYearlyTotal(Object amount) {
    return '約$amount／年';
  }

  @override
  String get financeSubsDueBadge => '期日到来';

  @override
  String get financeSubKindSubscription => 'サブスクリプション';

  @override
  String get financeSubKindBill => '請求';

  @override
  String get financeSubKindRent => '家賃';

  @override
  String get financeSubKindSalary => '給与';

  @override
  String get financeSubsFieldNextCharge => '次の予定日（任意）';

  @override
  String get financeBudgetMethodFlat => '自由設定';

  @override
  String get financeBudgetMethod503020 => '50/30/20';

  @override
  String get financeBudgetMethodZeroBased => 'ゼロベース';

  @override
  String financeBudgetUnassigned(Object amount) {
    return '未配分：$amount';
  }

  @override
  String financeBudgetOverAssigned(Object amount) {
    return '配分超過：$amount';
  }

  @override
  String get financeBudgetAllAssigned => 'すべてのお金に使い道が決まっています。';

  @override
  String get financeBudgetNoIncomeNote =>
      '今月の収入が未記録のため、目標額は算出できません。推測の数値は表示しません。';

  @override
  String get financeBudgetApply503020 => '実際の収入から適用';

  @override
  String get financeBudget503020Applied => '今月の実際の収入から3つの予算枠を設定しました';

  @override
  String get financeBudgetCatNeeds => '必要な支出';

  @override
  String get financeBudgetCatWants => '望みの支出';

  @override
  String get financeBudgetCatSavings => '貯蓄';

  @override
  String get financeReflectTitle => '一週間の振り返り';

  @override
  String financeReflectObservation(Object amount, Object category) {
    return '今週の支出は$amountで、最も多かったのは$categoryでした。';
  }

  @override
  String get financeReflectQuestion =>
      '納得のいく支出はどれで、習慣になっていた支出はどれでしょう。良し悪しを決めず、気づいたことを見てみましょう。';

  @override
  String get financeReflectCta => 'メモを残す';

  @override
  String get financeReflectJournalTitle => '一週間のお金の振り返り';

  @override
  String get financeReflectSaved => '日記に保存しました';

  @override
  String get financeDueNotifTitle => '定期項目の予定日です';

  @override
  String get financeDueNotifBody =>
      '家計画面で記録またはスキップを選んでください。確認なしに記録されることはありません。';

  @override
  String get financeReflectNotifTitle => '2分でお金を振り返る';

  @override
  String get financeReflectNotifBody => '一週間の終わりに、お金の使い道をさっと振り返りましょう。';

  @override
  String get brainInsightHideWrong => '誤り · 非表示';

  @override
  String get brainMiniChartInsufficient => 'データ不足';

  @override
  String get brainAskFieldHint => 'Brainに質問を入力…';

  @override
  String get brainAnswerNeedsModel =>
      'AIは利用できません。保存済みのデータと端末内のパターンは引き続き利用できます。';

  @override
  String get brainAnswerRoleTag => 'BRAIN';

  @override
  String brainAnswerGroundedCells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0個のセルをもとにしています。使用するのはあなたのデータだけです。';
  }

  @override
  String get brainSettingsTopBar => 'Brainの設定';

  @override
  String get brainSettingsSubtitle => 'Brainの利用状況、端末内保存、プライバシー設定を管理します。';

  @override
  String get brainSettingsPrivacySection => '🔒 プライバシー';

  @override
  String get brainSettingsPreparing => '準備中…';

  @override
  String get brainSettingsCycleSection => '🩸 月経・周期の記録';

  @override
  String get brainSettingsCycleDesc =>
      'すべてこの端末内に保存されます。有効にすると「今日」画面に周期カードが表示され、気分や睡眠とあわせて周期の段階が分析に使われます。';

  @override
  String get brainSettingsOpenCycleTracking => '周期の記録を有効にする';

  @override
  String get brainSettingsCycleCardOpened => '「今日」画面の周期カードを有効にしました。';

  @override
  String get brainSettingsStatsSection => '📊 BRAINの統計';

  @override
  String get brainSettingsReportDesc =>
      'AIの回答に誤りや不適切な内容がありましたか。報告を残せます。報告はこの端末内にのみ保存されます。';

  @override
  String get aiReportTitle => 'AIの回答を報告';

  @override
  String get aiReportSubtitle =>
      '不正確または不適切なAIの回答を報告します。報告はこの端末に保存されます。サポートへ自分でメール送信することもできます。';

  @override
  String get aiReportReasonInaccurate => '不正確';

  @override
  String get aiReportReasonInappropriate => '不適切';

  @override
  String get aiReportReasonUnhelpful => '役に立たない';

  @override
  String get aiReportReasonOther => 'その他';

  @override
  String get aiReportNoteHint => '詳細を追加（任意）';

  @override
  String get aiReportSubmit => '報告を保存';

  @override
  String get aiReportSaved => 'ありがとうございます。報告をこの端末に保存しました。';

  @override
  String get brainSettingsResetSection => '🗑 BRAINをリセット';

  @override
  String get brainSettingsResetDesc =>
      'Brain内のすべての知識セルを完全に削除します。この操作は取り消せません。十分にご注意ください。';

  @override
  String get brainSettingsResetting => 'リセット中…';

  @override
  String get brainSettingsResetButton => 'Brainをリセット';

  @override
  String get brainSettingsDisclaimerPlain =>
      'Brainはこの端末内に保存されます。オンラインAIが受け取るのは、リクエストごとにあなたが承認したテキストだけです。提案は情報提供のみを目的とし、医療や投資の助言ではありません。';

  @override
  String get brainSettingsDisclaimer =>
      'Brainの提案は、アプリ内で利用できる情報をもとにしています。情報提供のみを目的とし、診断や投資助言ではありません。';

  @override
  String get brainSettingsPrivacyCard =>
      'Brainの記録はこの端末に保存されます。ここには保存状態が表示され、一時保存の場合は警告が出ます。任意のオンラインAIに送信されるのは、各リクエストで承認したテキストのみです。クラウド同期と外部データソースは、それぞれ別に選択します。';

  @override
  String get brainStorageFallbackWarning =>
      'この端末で暗号化されたBrainデータベースを開けなかったため、一時メモリで動作しています。このセッションで書き込んだ内容は保存されず、アプリを閉じると失われます。通常はアプリの再起動で解消します。';

  @override
  String get brainSettingsModelLabel => 'モデル';

  @override
  String get brainSettingsTierLabel => '機能レベル';

  @override
  String get brainSettingsStatusLabel => '状態';

  @override
  String get brainSettingsStatusLoaded => '読み込み済み';

  @override
  String get brainSettingsCapabilitiesLabel => '機能';

  @override
  String get brainTierBasic => '基本（テキストのみ）';

  @override
  String get brainTierStandard => '標準（テキスト＋RAG）';

  @override
  String get brainTierFull => 'フル（マルチモーダル）';

  @override
  String get brainTierNone => 'なし';

  @override
  String get brainCapabilityGenerate => 'テキスト生成';

  @override
  String get brainCapabilityEmbed => '意味検索';

  @override
  String get brainCapabilityFunctionCall => '構造化データの抽出';

  @override
  String get brainCapabilityTranscribe => '音声からテキストへ';

  @override
  String get brainCapabilityVision => '画像の理解';

  @override
  String get brainSettingsCellCountEmpty =>
      'Brainにはまだ知識セルがありません。「Brainセットアップ」で初期データを入れるか、「Z-Report」で一日を処理しましょう。';

  @override
  String brainSettingsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'Brainには$_temp0個の知識セルがあります。';
  }

  @override
  String get brainSettingsDownloadFailed =>
      'モデルを読み込めませんでした。端末の空きメモリを確認してください。新規ダウンロードにはネットワーク接続、ダウンロードへの同意、検証済みのHugging Face認証情報が必要です。再試行できます。';

  @override
  String get brainSettingsResetDone => 'Brainをリセットしました。';

  @override
  String get brainSettingsResetDialogBody =>
      'Brain内のすべての知識セル（健康プロフィール、目標、処理済みの日々、抽出したパターン）を完全に削除します。';

  @override
  String get brainSettingsResetIrreversible => 'この操作は取り消せません。';

  @override
  String get brainSettingsCancel => 'キャンセル';

  @override
  String get brainSetupTopBar => 'Brainセットアップ';

  @override
  String get brainSetupTitle => 'Brainに情報を登録';

  @override
  String get brainSetupSubtitle =>
      '入力した情報は端末内に保存され、あなた専用のBrainを作るために使われます。オンラインAIへのリクエストに自動で添付されることはなく、任意のAIが送信するのは毎回あなたが承認したテキストだけです。すべて任意なので、共有したい範囲で入力してください。';

  @override
  String get privacyHook3 =>
      '任意のオンラインAIには、接続と、リクエストごとの送信テキストへの承認が必要です。承認画面には提供元とモデルが表示されます。手動の記録はAIなしで利用できます。';

  @override
  String get brainSetupHealthSection => '🩺 健康プロフィール';

  @override
  String get brainSetupHealthDesc =>
      'Brainが提案の安全性に配慮するための情報です。入力内容は診断ではなく、背景情報として使われます。';

  @override
  String get brainSetupDiseasesLabel => '持病・症状';

  @override
  String get brainSetupDiseasesHint => '例：2型糖尿病';

  @override
  String get brainSetupAllergiesLabel => 'アレルギー';

  @override
  String get brainSetupAllergiesHint => '例：ピーナッツ、花粉';

  @override
  String get brainSetupMedicationsLabel => '服用中の薬';

  @override
  String get brainSetupMedicationsHint => '例：メトホルミン';

  @override
  String get brainSetupSupplementsLabel => 'サプリメント';

  @override
  String get brainSetupSupplementsHint => '例：ビタミンD、オメガ3';

  @override
  String get brainSetupCurrentSelfSection => '🪞 今の自分';

  @override
  String get brainSetupCurrentSelfHint => '今の自分をどのように表現しますか？';

  @override
  String get brainSetupDreamSelfSection => '✨ なりたい自分';

  @override
  String get brainSetupDreamSelfHint => 'どのような自分になりたいですか？';

  @override
  String get brainSetupGoalsSection => '🎯 目標';

  @override
  String get brainSetupGoalsDesc => '具体的でも、抽象的でもかまいません。';

  @override
  String get brainSetupGoalsLabel => 'あなたの目標';

  @override
  String get brainSetupGoalsHint => 'マラソンを走る／画面を見る時間を減らす…';

  @override
  String get brainSetupSeeding => 'Brainを作成中…';

  @override
  String get brainSetupBuildButton => '自分のBrainを作成';

  @override
  String get brainSetupSkipButton => '今はスキップ';

  @override
  String get brainSetupNeedAtLeastOne =>
      'Brainを作成するには、持病、目標、「今の自分」など、少なくとも一つの情報を入力してください。';

  @override
  String brainSetupBuiltSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0件の情報からBrainを作成しました。';
  }

  @override
  String brainSetupResultSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0件の情報からBrainを作成しました。これからは、あなたのデータだけをもとに日々を読み取ります。';
  }

  @override
  String get brainSetupResultEmpty =>
      'Brainに追加する情報が見つかりませんでした。必要に応じて項目を入力し、再試行してください。';

  @override
  String get brainSetupResultRoleTag => 'BRAIN · 作成済み';

  @override
  String get brainSetupDisclaimer =>
      '入力した情報は端末内に保存されます。提案は情報提供のみを目的とし、診断や投資助言ではありません。';

  @override
  String get brainSetupAddButton => '追加';

  @override
  String get brainZReportMicFailed =>
      'マイクを起動できませんでした。録音は開始されず、何も収録されていません。マイクの権限を確認するか、下に一日の内容を入力してください。';

  @override
  String get brainZReportMicDenied =>
      'マイクへのアクセスが拒否されたため、録音は始まりませんでした。許可するには、設定を開いてこのアプリの権限でマイクをオンにしてください。または、下に今日のことを入力できます。';

  @override
  String get brainZReportMicOpenSettings => '設定を開く';

  @override
  String get brainZReportPhotoPrompt =>
      'この写真に写っている食べ物と飲み物を、おおよその分量とともに説明してください。短い一文で答えてください。確信がない場合は、推測せず、その旨を伝えてください。';

  @override
  String get brainZReportPhotosPartlyAnalyzed =>
      '一部の写真は分析できず、対象から除外されました。処理する前に上のテキストを確認してください。';

  @override
  String get brainZReportPhotosNotAnalyzed =>
      '写真は分析されませんでした。写真の分析は現在利用できません。写真は今日のレポートに追加されていません。';

  @override
  String get brainZReportAbsentValue => 'なかった';

  @override
  String get brainZReportTopBar => 'Z-Report';

  @override
  String get brainZReportTitle => '一日の内容をBrainに取り込む';

  @override
  String get brainZReportSubtitle =>
      '夜に、その日を数文で振り返りましょう。Brainはあなたのデータだけから学び、データは端末内に保存されます。オンラインAIで処理する場合は、あなたが承認したテキストだけが送信されます。';

  @override
  String get brainZReportVoiceSection => '🎙 音声レポート';

  @override
  String get brainZReportVoiceDesc =>
      '録音を開始し、一日のことを話してから停止してください。文字起こし後、下のテキストを編集できます。最初から手入力することもできます。';

  @override
  String get brainZReportFoodSection => '🍽 食事の写真';

  @override
  String get brainZReportFoodDesc =>
      '食事を撮影しましょう。AIの準備ができると、各写真の食べ物の種類と分量を自動分析します。';

  @override
  String get brainZReportTakePhoto => '写真を撮る';

  @override
  String get brainZReportPickGallery => '写真ライブラリから選択';

  @override
  String get brainZReportAutoAnalyzed => 'AIの準備ができると自動で分析されます。';

  @override
  String get brainZReportProcessSection => '📝 一日を処理';

  @override
  String get brainZReportProcessing => 'Brainが処理しています…';

  @override
  String get brainZReportEmptyNote => '処理するには、まず一日の内容を数文で入力するか、食事の写真を追加してください。';

  @override
  String get brainZReportNoMetrics => 'このレポートから測定可能な情報をまだ抽出できませんでした。';

  @override
  String brainZReportResultProcessed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0件の測定値をBrainに取り込みました。この日のデータが分野をまたぐパターンに反映されます。';
  }

  @override
  String get brainZReportResultRoleTag => 'BRAIN · 処理済み';

  @override
  String brainZReportNeedsConfirmation(Object metrics) {
    return '次の指標は重複の可能性があるため、確認待ちです：$metrics。';
  }

  @override
  String get brainZReportTranscriptHint =>
      '今日は何をしましたか？ 例：「水を2リットル飲み、8,000歩歩き、夕方に30分散歩した…」';

  @override
  String get brainZReportTranscribing => '文字起こし中…';

  @override
  String get brainZReportStopRecording => '録音を停止';

  @override
  String get brainZReportStartRecording => '録音を開始';

  @override
  String get brainZReportRecordingPulse => '録音中';

  @override
  String get brainZReportDisclaimer => '提案は情報提供のみを目的とし、診断や投資助言ではありません。';

  @override
  String get brainCycleOptInQuestion => '月経・周期を記録しますか？';

  @override
  String get brainCycleOptInPrivacy =>
      'すべて端末内に保存され、外部には送信されません。いつでも無効にして、すべてのデータを削除できます。';

  @override
  String get brainCycleOptInYes => 'はい、設定する';

  @override
  String get brainCycleOptInNo => 'いいえ';

  @override
  String get brainCycleOptInSkip => '今はスキップ';

  @override
  String get brainCycleSetupTitle => '周期の設定';

  @override
  String get brainCycleAvgLength => '平均周期日数';

  @override
  String get brainCycleLastPeriodStart => '前回の月経開始日';

  @override
  String get brainCycleRegularityLabel => '周期の規則性';

  @override
  String get brainCycleStatusOptional => '状態（任意）';

  @override
  String get brainCycleClear => 'クリア';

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
    return '$_temp0日';
  }

  @override
  String get brainCycleChange => '変更';

  @override
  String get brainCycleTodaysPhase => '今日の段階';

  @override
  String saglikDetayStringsBloodLastTest(String date) {
    return '最新の検査 · $date';
  }

  @override
  String get saglikDetayStringsBloodValuesWord => '項目';

  @override
  String saglikDetayStringsBloodReference(
    String low,
    String high,
    String unit,
  ) {
    return '基準値 $low～$high $unit';
  }

  @override
  String get saglikDetayStringsThisValue => 'この値';

  @override
  String get saglikDetayStringsConsultTag => '医師に相談';

  @override
  String get saglikDetayStringsRecoveryToday => '回復 · 今日';

  @override
  String get saglikDetayStringsFactors => '要因';

  @override
  String get saglikDetayStringsRecoveryEmptyBody =>
      '睡眠、HRV、心拍数のデータが入ると、回復がここに表示されます。';

  @override
  String get saglikDetayStringsStressDailyEmpty => 'ストレスの記録はまだありません。';

  @override
  String get saglikDetayStringsAnalysisHeroLabel => '分析 · 最新';

  @override
  String saglikDetayStringsAnalysisHeroCaption(int perf, int def) {
    return 'パフォーマンス $perf件 · 栄養と代謝 $def件';
  }

  @override
  String get saglikDetayStringsAnalysisCountWord => '件のインサイト';

  @override
  String get saglikDetayStringsSeverityAlert => '警告';

  @override
  String get saglikDetayStringsSeverityWarning => '注意';

  @override
  String get saglikDetayStringsSeverityNudge => '提案';

  @override
  String get saglikDetayStringsSeverityInfo => '情報';

  @override
  String get saglikDetayStringsProgramTrainingTab => 'トレーニング';

  @override
  String get saglikDetayStringsProgramNutritionTab => '栄養';

  @override
  String get saglikDetayStringsProgramMedsTab => '薬';

  @override
  String get saglikDetayStringsProgramRoutineTab => 'ルーティン';

  @override
  String get saglikDetayStringsProgramReadOnlyNote =>
      'この画面には保存したプログラムが表示されます。チャットでの変更は近日対応予定です。';

  @override
  String get saglikDetayStringsProgramActive => '有効';

  @override
  String get saglikDetayStringsProgramPaused => '一時停止中';

  @override
  String get brainCycleEdit => '編集';

  @override
  String get brainCycleLengthRow => '周期日数';

  @override
  String brainCycleLengthDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0日';
  }

  @override
  String get brainCycleStatusRow => '状態';

  @override
  String get brainCycleRegularityRegular => '規則的';

  @override
  String get brainCycleRegularityIrregular => '不規則';

  @override
  String get brainCycleStatusPregnancy => '妊娠中';

  @override
  String get brainCycleStatusBreastfeeding => '授乳中';

  @override
  String get brainCycleStatusBirthControl => '避妊中';

  @override
  String get brainCycleStatusPerimenopause => '更年期移行期';

  @override
  String get brainCycleSyncAction => 'ヘルスデータから更新';

  @override
  String get brainCycleSyncDialogTitle => '周期の基準日を更新しますか？';

  @override
  String brainCycleSyncDialogBody(String date) {
    return 'ヘルスデータでは、前回の月経開始日は$dateです。この日付を周期の基準日に設定しますか？';
  }

  @override
  String get brainCycleSyncDialogConfirm => '更新';

  @override
  String get brainCycleSyncDialogCancel => 'キャンセル';

  @override
  String get brainCycleSyncNoData => 'ヘルスデータに月経の記録が見つかりませんでした。';

  @override
  String get brainCycleSyncDenied =>
      '権限が拒否されました。同期するには、ヘルスケアの設定でアクセスを許可してください。';

  @override
  String get brainCycleSyncPrivacyNote =>
      'Appleヘルスケア／Health Connectから直接読み取ります。データは端末の外に出ません。';

  @override
  String get brainMoodErrorRead => '現在読み取れません。データは端末に安全に保存されています。';

  @override
  String get brainMoodRetry => '再試行';

  @override
  String get brainMoodTodayLabel => '今日';

  @override
  String get brainMoodEditLink => '編集';

  @override
  String get brainMoodRow => '今の気分';

  @override
  String get brainEnergyRow => '活力';

  @override
  String get brainMoodFormTitle => '今日の調子はいかがですか？';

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
  String get brainMoodHistoryDisconnected => '接続できませんでした。データは端末に安全に保存されています。';

  @override
  String get brainMoodHistoryEmpty => '気分の記録がまだありません。最初の記録をつけてみましょう。';

  @override
  String get brainMoodHistoryLast30 => '過去30日間';

  @override
  String get brainMoodHistorySubtitle => '日々の気分。数値が高いほど良い状態です。';

  @override
  String get brainMoodHistoryRecentEntries => '最近の記録';

  @override
  String brainMoodHistoryEntryValue(Object mood, Object energy) {
    return '気分$mood · 活力$energy/5';
  }

  @override
  String get brainStreakCurrent => '現在の継続日数';

  @override
  String get brainStreakLongest => '最長記録';

  @override
  String brainStreakRestart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return 'また始めましょう。これまでの最長は$_temp0日です 💪';
  }

  @override
  String get brainStreakOneDay => '1日';

  @override
  String brainStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0日';
  }

  @override
  String get brainStreakFreezeActive => 'フリーズ中 — 継続記録は保護されています';

  @override
  String get brainStreakHeatmapEmpty => 'まだデータがありません。最初の一日を完了しましょう。';

  @override
  String get brainStreakLegendCompleted => '完了';

  @override
  String get brainStreakLegendSkipped => 'スキップ';

  @override
  String get brainStreakLegendMissed => '未達成';

  @override
  String get brainStreakBadgeDay => '日';

  @override
  String get brainDomainAddAction => '＋追加';

  @override
  String get brainDomainTodayLabel => '今日';

  @override
  String get brainDomainDailySummaryEmpty =>
      '今日のまとめはまだありません。一日の経過とともに情報が追加されます。';

  @override
  String get educationAreaTitle => '分野 · 学習';

  @override
  String get educationPillToday => '今日';

  @override
  String get educationPillCourses => '講座';

  @override
  String get educationPillBooks => '本';

  @override
  String get educationCoursesEmpty => 'まだ講座を追加していません。';

  @override
  String get educationBooksEmpty => 'まだ本を追加していません。';

  @override
  String get lifeDailySummaryTitle => '一日のまとめ';

  @override
  String get domainContentEmptyDefault => 'まだデータがありません。最初の記録をつけましょう。';

  @override
  String get healthRoleCoach => 'コーチ';

  @override
  String get brainMetricWater => '水分';

  @override
  String get brainMetricSleep => '睡眠';

  @override
  String get brainMetricSteps => '歩数';

  @override
  String get brainMetricMood => '気分';

  @override
  String get brainMetricWorkout => 'トレーニング';

  @override
  String get brainMetricWeight => '体重';

  @override
  String get brainMetricCaffeine => 'カフェイン';

  @override
  String get brainMetricScreenTime => 'スクリーンタイム';

  @override
  String get brainMetricMeditation => '瞑想';

  @override
  String get brainMetricReading => '読書';

  @override
  String get brainMetricGratitude => '感謝';

  @override
  String get brainMetricEnergy => '活力';

  @override
  String get brainMetricCyclePhase => '周期の段階';

  @override
  String get brainMetricCalories => 'カロリー';

  @override
  String get brainMetricAnxiety => '不安';

  @override
  String get brainMetricHeight => '身長';

  @override
  String get brainMetricSpending => '支出';

  @override
  String get mcpApproveUnnamed =>
      '一部の記録は共有されません。あなた自身が入力したと確認できないか、あなたの言語での名前がアプリにないためです。';

  @override
  String get educationPillPomodoro => 'ポモドーロ';

  @override
  String get educationPillPlan => '計画';

  @override
  String get educationPillReview => '振り返り';

  @override
  String get educationAddTaskTemplateChip => 'タスク・テンプレートを追加';

  @override
  String get educationHubSheetTitle => '学習 · タスク・テンプレートを追加';

  @override
  String get educationHubSheetSubtitle => '簡単なタスク、既成テンプレート、詳細ツールから選べます。';

  @override
  String get educationSectionQuickAdd => 'クイック追加';

  @override
  String get educationHubNewTaskTitle => '新しいタスク';

  @override
  String get educationHubNewTaskSub => '講座、本、課題を追加';

  @override
  String get educationHubNewBookTitle => '新しい本';

  @override
  String get educationHubNewBookSub => '読書リストに追加';

  @override
  String get educationSectionStudyTemplates => '学習テンプレート';

  @override
  String get educationHubPomodoroVariantsTitle => 'ポモドーロの種類';

  @override
  String get educationHubPomodoroVariantsSub => '基本の25/5、52/17、90分 · 5種類';

  @override
  String get educationHubStudyTechniquesTitle => '学習法';

  @override
  String get educationHubStudyTechniquesSub => '間隔反復、アクティブリコール、ファインマン法';

  @override
  String get educationSectionAdvancedTools => '詳細ツール';

  @override
  String get educationHubWeeklyPlanningTitle => '週間計画';

  @override
  String get educationHubWeeklyPlanningSub => '講座ごとの週間学習目標';

  @override
  String get educationHubWeeklyReviewTitle => '一週間の振り返り';

  @override
  String get educationHubWeeklyReviewSub => '記録した学習時間と週間計画を比較';

  @override
  String get educationHubRoutineTemplatesTitle => 'ルーティンのテンプレート';

  @override
  String get educationHubRoutineTemplatesSub => '朝の学習時間';

  @override
  String get educationHubHistoryTitle => '履歴';

  @override
  String get educationHubHistorySub => '記録した学習の履歴';

  @override
  String get educationHeroThisWeek => '今週';

  @override
  String get educationHeroStudyLabel => '学習済み';

  @override
  String get educationPomodoroAppBar => '学習 · ポモドーロ';

  @override
  String educationPomodoroSessionHeadline(Object session, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return 'セッション$session · 残り$_temp0分。';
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
  String get educationPomodoroTodaySessions => '今日の学習記録';

  @override
  String get educationPomodoroTodayTotalFocus => '今日の学習時間';

  @override
  String get educationHistoryAppBar => '学習 · 履歴';

  @override
  String get educationHistoryStudyHistory => '学習履歴';

  @override
  String get educationHistorySubtitle => '学習の継続状況と最近の数週間。';

  @override
  String get educationHistoryEmpty =>
      '学習時間の記録がまだありません。完了したポモドーロセッションや手入力した学習記録が、ここに蓄積されます。';

  @override
  String get educationHistoryRecentWeeks => '最近の週';

  @override
  String get educationHistoryThisWeek => '今週';

  @override
  String get educationHistoryLastWeek => '先週';

  @override
  String get educationHistoryTwoWeeksAgo => '2週間前';

  @override
  String get educationHistoryThreeWeeksAgo => '3週間前';

  @override
  String get educationHistoryConsistencyHeatmap => '継続状況のヒートマップ';

  @override
  String get educationHistoryLast90Days => '過去90日間';

  @override
  String get educationRoutineEditorAppBar => '学習 · スケジュールを編集';

  @override
  String get educationRoutineEditorNoBlocks => 'この日の時間枠はありません';

  @override
  String get educationRoutineEditorAddBlock => '時間枠を追加';

  @override
  String get educationRoutineEditorNewBlock => '新しい時間枠';

  @override
  String get educationRoutineEditorAddStudyBlock => '学習時間枠を追加';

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
    return '今日は$minutes分取り組みました';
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
  String get educationTaskDetailMarkCompleted => '完了にする';

  @override
  String get educationTaskDetailTaskCompleted => 'タスクが完了しました';

  @override
  String get educationTaskDetailTodayActivity => '今日の取り組み';

  @override
  String get saglikStringsSleepDetail => '睡眠の詳細';

  @override
  String get saglikStringsWeek => '週';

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
    return '直近$_temp0夜 · 平均';
  }

  @override
  String get saglikStringsSleepBest => '最高';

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
    return '直近$_temp0夜';
  }

  @override
  String get saglikStringsSleepTarget7 => '目標 7時間';

  @override
  String get saglikStringsLastNight => '昨夜';

  @override
  String get saglikStringsSleepTotal => '睡眠時間';

  @override
  String get saglikStringsSleepInBed => '就床時間';

  @override
  String get saglikStringsSleepScore => '睡眠スコア';

  @override
  String get saglikStringsSleepScoreHow =>
      '眠った長さと、わかる場合は寝床にいた時間のうち眠っていた割合から出します。どの夜もその夜だけで数えます。';

  @override
  String get saglikStringsSleepAwake => '覚醒';

  @override
  String saglikStringsLastRecordOf(int day, int month) {
    return '最後の記録 · $month月$day日';
  }

  @override
  String get saglikStringsSleepEfficiency => '睡眠効率';

  @override
  String get saglikStringsSleepEmpty => '睡眠の記録はまだありません。チャットで伝えることもできます。';

  @override
  String saglikStringsSleepInsightBelow(int pct) {
    return 'この期間の平均睡眠時間は、目標より$pct%少なくなっています。';
  }

  @override
  String saglikStringsSleepInsightMeets(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights',
      one: '$nights',
    );
    return '記録された$_temp0夜の平均は、目標と同じかそれ以上です。';
  }

  @override
  String get saglikStringsHourUnit => '時間';

  @override
  String get saglikStringsMinUnit => '分';

  @override
  String get saglikStringsNoData => 'データはまだありません。';

  @override
  String get saglikStringsStressFactors => '要因';

  @override
  String get saglikStringsStressNoInputsNote =>
      'スコアは、端末と記録のデータだけで計算されます。足りない要因は既定値で数えられます。';

  @override
  String get saglikStringsMedsTaken => '服用済み';

  @override
  String get saglikStringsMedsPending => '未服用';

  @override
  String get saglikStringsMedsEmpty => '今日の薬やサプリメントの予定はありません。';

  @override
  String get saglikStringsMealsEmpty => '今日の食事の予定はありません。';

  @override
  String get saglikStringsWaterToday => '水分 · 今日';

  @override
  String get saglikStringsWaterEmpty => '今日の水分の記録はまだありません。';

  @override
  String get saglikStringsWaterLogs => '今日の記録';

  @override
  String saglikStringsWaterGoal(int ml) {
    return '目標 $ml ml';
  }

  @override
  String get saglikStringsWorkoutRest => '今日は休息日です。';

  @override
  String get saglikStringsProgramToday => '今日のプログラム';

  @override
  String get saglikStringsCardioEmpty => '今日の有酸素運動の予定はありません。';

  @override
  String get saglikStringsStretchEmpty => '今日のストレッチの予定はありません。';

  @override
  String get saglikStringsDone => '完了';

  @override
  String educationTaskDetailHistoryProgress(Object percent, Object minutes) {
    return '$percent% · $minutes分学習済み';
  }

  @override
  String educationTaskDetailSnackSaved(Object minutes, Object percent) {
    return '$minutes分 · $percent%を保存しました';
  }

  @override
  String get educationTrackerDetailAppBarFallback => '学習 · 測定';

  @override
  String get educationTrackerDetailNotFound => '測定が見つかりません。';

  @override
  String get educationTrackerDetailCurrentProgress => '現在の進捗';

  @override
  String get educationTrackerDetailThisWeek => '今週';

  @override
  String educationTrackerDetailBehindByMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '目標まであと$_temp0分';
  }

  @override
  String get educationTrackerDetailOnPlan => '予定どおり';

  @override
  String get educationTrackerDetailGoals => '目標';

  @override
  String get educationTrackerDetailWeeklyGoal => '週間目標';

  @override
  String get educationTrackerDetailMonthlyGoal => '月間目標';

  @override
  String get educationTrackerDetailDeadline => '締め切り';

  @override
  String get educationTrackerDetailHealthScore => '測定の健全性スコア';

  @override
  String educationTrackerDetailScore(Object score) {
    return 'スコア：$score/100';
  }

  @override
  String get educationTrackerDetailHealthAllGreat => '• とても順調です！';

  @override
  String get educationTrackerDetailHealthLockedScore => 'スコア：85/100';

  @override
  String get educationTrackerDetailHealthLockedReason => '• 継続的に記録しています…';

  @override
  String get educationTrackerDetailForecast => '長期予測';

  @override
  String get educationTrackerDetailForecastLocked =>
      '現在のペース（週平均140分）では、年間目標の約78%に達する見込みです。';

  @override
  String get educationTrackerDetailAdaptiveSuggestion => '状況に応じた目標の提案';

  @override
  String educationTrackerDetailCrushingGoal(Object percent) {
    return '週間目標を大きく上回っています（$percent%）！ 目標を10%引き上げますか？';
  }

  @override
  String get educationTrackerDetailApply => '適用';

  @override
  String get educationTrackerDetailAddToTomorrow => '明日の計画に追加（＋30分）';

  @override
  String get educationTrackerDetailAddToWeeklyPackage => '週間パッケージに追加';

  @override
  String get educationWeeklyReviewAppBar => '学習 · 一週間の振り返り';

  @override
  String get educationWeeklyReviewExporting => 'レポートを書き出し中…';

  @override
  String get educationWeeklyReviewThisWeek => '今週';

  @override
  String get educationWeeklyReviewSubtitle => '今週の取り組み。';

  @override
  String get educationWeeklyReviewWeeklyPerformance => '週間の達成状況';

  @override
  String educationWeeklyReviewStudyTotal(Object hours) {
    return '$hours学習済み';
  }

  @override
  String educationWeeklyReviewGoalsCompleted(Object score) {
    return '今週の目標の$score%を達成しました。';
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
  String get educationAnalyticsSubtitle => '30日間の取り組みを可視化。';

  @override
  String get educationAnalyticsKpiTotalHours => '合計時間';

  @override
  String get educationAnalyticsKpiActiveDays => '取り組んだ日数';

  @override
  String get educationAnalyticsKpiStreak => '継続日数';

  @override
  String get educationAnalyticsKpiFocusPercent => '集中率';

  @override
  String get educationAnalyticsDailyHours => '過去30日間 · 日別学習時間';

  @override
  String get educationAnalyticsLegendLow => '少ない';

  @override
  String get educationAnalyticsLegendHigh => '多い';

  @override
  String get educationAnalyticsLegendToday => '今日';

  @override
  String get educationAnalyticsFocusByHour => '時間帯別の集中度';

  @override
  String get educationAnalyticsSubjectDistribution => '科目別の割合';

  @override
  String get educationAnalyticsFootnote =>
      '集中率には、ポモドーロ中の中断やスマートフォンの使用が考慮されます。時間帯別の集中度は、直近90日間を対象としています。';

  @override
  String get educationWeeklyPlanAppBar => '学習 · 週間計画';

  @override
  String get educationWeeklyPlanGoalLabel => '週間目標';

  @override
  String get educationWeeklyPlanSetGoal => '目標を設定しましょう。';

  @override
  String get educationWeeklyPlanTotalHours => '一週間の合計時間';

  @override
  String get educationWeeklyPlanAllocate => '時間を配分';

  @override
  String get educationWeeklyPlanDistribute => '取り組み中の講座に、目標の学習時間を配分しましょう。';

  @override
  String get educationWeeklyPlanNoCourses => '計画する講座がありません。';

  @override
  String get educationWeeklyPlanSave => '週間計画を保存';

  @override
  String get educationWeeklyPlanSaved => '計画を保存しました！';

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
  String get financeTopBarHome => '分野 · 家計';

  @override
  String get financeTopBarPortfolio => '家計 · ポートフォリオ';

  @override
  String get financeTopBarBudget => '家計 · 予算';

  @override
  String get financeTopBarGoals => '家計 · 目標';

  @override
  String get financeTopBarNews => '家計 · ニュース';

  @override
  String get financeTopBarNewEntry => '家計 · 新しい取引';

  @override
  String get financeRoleTagFinance => '家計';

  @override
  String get financeRoleTagPlanner => 'プランナー';

  @override
  String get financeRoleTagGuide => 'ガイド';

  @override
  String get financeRoleTagCommentator => 'アナリスト';

  @override
  String get financeAddTransactionTemplateChip => '取引・テンプレートを追加';

  @override
  String get financeHubSheetTitle => '家計 · 取引・テンプレートを追加';

  @override
  String get financeHubSheetSubtitle => '簡単な取引入力、家計テンプレート、管理機能から選べます。';

  @override
  String get financeSectionQuickTransaction => 'かんたん取引入力';

  @override
  String get financeHubQuickEntryTitle => '取引をすばやく入力';

  @override
  String get financeHubQuickEntrySub => '収入、支出、振替を一つのフォームで';

  @override
  String get financeSectionFinanceTemplates => '家計テンプレート';

  @override
  String get financeHubBudgetSystemsTitle => '予算管理法';

  @override
  String get financeHubBudgetSystemsSub => '50/30/20、ゼロベース、封筒式 · 4種類';

  @override
  String get financeHubInvestmentStrategiesTitle => '投資戦略';

  @override
  String get financeHubInvestmentStrategiesSub =>
      'DCA、3ファンド、60/40、オールウェザー、FIRE';

  @override
  String get financeHubDebtPlansTitle => '返済計画';

  @override
  String get financeHubDebtPlansSub => 'スノーボール、アバランチ、借り換え・一本化';

  @override
  String get financeSectionManagement => '管理';

  @override
  String get financeHubPortfolioMgmtTitle => 'ポートフォリオ管理';

  @override
  String get financeHubPortfolioMgmtSub => '資産配分';

  @override
  String get financeHubBudgetSub => 'カテゴリ別の上限';

  @override
  String get financeHubGoalsSub => '生活防衛資金、住まい、休暇';

  @override
  String get financeHubSubscriptionsSub => '利用中・未使用の契約を確認';

  @override
  String get financeHubNewsSub => '市場とポートフォリオ';

  @override
  String get financeHubRulesTitle => 'カテゴリ自動設定ルール';

  @override
  String get financeHubRulesSub => '支払先 → カテゴリ';

  @override
  String get financeHeroNetWorthLabel => '純資産';

  @override
  String get financeEntryAddIncomeTitle => '収入を追加';

  @override
  String get financeEntryAddExpenseTitle => '支出を追加';

  @override
  String get financeEntryAddSavingsTitle => '貯蓄を追加';

  @override
  String get financeEntryDefaultTitle => '家計';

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
  String get financeEntryTargetInvestmentLabel => '対象の投資';

  @override
  String get financeEntryNoteHint => 'メモ（任意）';

  @override
  String financeEntrySaveButton(Object noun) {
    return '$nounを保存';
  }

  @override
  String financeEntryTodaysRecords(Object noun) {
    return '今日の$nounの記録';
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
  String get financeQuickFieldDescription => '内容';

  @override
  String get financeQuickFieldDate => '日付';

  @override
  String get financeQuickFieldAccount => '口座';

  @override
  String get financeQuickFieldTag => 'タグ';

  @override
  String get financeQuickAddTagPlaceholder => '＋タグを追加';

  @override
  String get financeQuickCategoryLabel => 'カテゴリ';

  @override
  String get financeCategoryGroceries => '食料品';

  @override
  String get financeCategoryFood => '食費';

  @override
  String get financeCategoryTransport => '交通費';

  @override
  String get financeCategoryBills => '請求・公共料金';

  @override
  String get financeCategoryHealth => '健康';

  @override
  String get financeCategoryEntertainment => '娯楽';

  @override
  String get financeCategoryEducation => '学習';

  @override
  String get financeCategoryOther => 'その他';

  @override
  String get financeQuickAiCategorized => '「食料品」カテゴリに分類しました。';

  @override
  String get financeQuickAiCategorizedDetail =>
      '場所、金額、時間から、Migrosでの食料品購入のパターンに一致しました。誤りがあれば、下で変更してください。';

  @override
  String get financeBudgetSectionCategories => 'カテゴリ';

  @override
  String get financeBudgetSectionFixedExpenses => '固定費（自動）';

  @override
  String get financeRulesBackLabel => '家計';

  @override
  String get financeRulesNewRuleLink => '＋新しいルール';

  @override
  String get financeRulesHeroTitle => 'カテゴリの自動設定\nルール。';

  @override
  String financeRulesActiveCountLabel(Object count) {
    return 'カテゴリ自動設定ルール · $count件有効';
  }

  @override
  String get financeRulesHeroSubtitle =>
      '「取引が追加されると、ルールを順番に確認し、最初に一致したカテゴリを設定します。」';

  @override
  String get financeRulesStatActive => '有効なルール';

  @override
  String get financeRulesStatTotal => 'ルールの総数';

  @override
  String get financeRulesStatAccuracy => '正確率';

  @override
  String financeRulesDeletedSnack(Object name) {
    return 'ルール「$name」を削除しました';
  }

  @override
  String get financeRulesFooterNote =>
      'ルールは順番に適用され、最初の一致が優先されます。新しい取引は自動で分類されますが、いつでも手動でカテゴリを変更できます。';

  @override
  String get financeRulesDismissDelete => '削除';

  @override
  String financeRulesPriorityLabel(Object priority) {
    return '優先順位$priority';
  }

  @override
  String get financeRulesEmptyState => '「まだルールがありません。追加すると、今後の取引が自動で分類されます。」';

  @override
  String get financeRulesCreateFirstButton => '＋最初のルールを作成';

  @override
  String get financeRulesEditorTitle => '新しいルール。';

  @override
  String get financeRulesEditorSubtitle =>
      '「条件を入力し、設定先のカテゴリを選んでください。最初の取引で試します。」';

  @override
  String get financeRulesEditorIfLabel => '条件';

  @override
  String get financeRulesFieldDescription => '内容';

  @override
  String get financeRulesFieldAmount => '金額';

  @override
  String get financeRulesFieldAccount => '口座';

  @override
  String get financeRulesContainsLabel => '含む';

  @override
  String get financeRulesValueHint => 'スターバックス、コーヒーショップ';

  @override
  String get financeRulesAssignCategoryLabel => '設定するカテゴリ';

  @override
  String get financeRulesCategoryHint => 'カフェ';

  @override
  String get financeRulesApplyNote =>
      '「今後、このルールに一致する取引を追加すると、自動で分類されます。既存の取引のカテゴリは変更されません。」';

  @override
  String get financeRulesCancelButton => 'キャンセル';

  @override
  String get financeRulesSaveButton => 'ルールを保存';

  @override
  String get financeGoalsSectionActive => '取り組み中の目標';

  @override
  String get financeGoalsSectionCompleted => '達成済み';

  @override
  String get financeGoalsHeaderLabel => '目標全体の進捗';

  @override
  String get financeNewsSectionMarketSummary => '市場の概要';

  @override
  String get financeNewsHeroTitle => '今日の見出し。';

  @override
  String get financeNewsEmptyState => 'ニュースはありません。';

  @override
  String get financeNewsSentimentPositive => '強気';

  @override
  String get financeNewsSentimentNegative => '弱気';

  @override
  String get financeNewsSentimentNeutral => '中立';

  @override
  String get financePortfolioSectionAllocation => '資産配分';

  @override
  String get financePortfolioSectionHoldings => '保有資産';

  @override
  String get financePortfolioSectionMonthlySummary => '月間のまとめ';

  @override
  String get financePortfolioNetWorthLabel => '純資産';

  @override
  String get financePortfolioLast30Days => '過去30日間';

  @override
  String get financeSubsBackLabel => '家計';

  @override
  String get financeSubsAddButton => '＋サブスクリプションを追加';

  @override
  String get financeSubsCancelBothLink => '両方解約する →';

  @override
  String get financeSubsFooterNote => '利用状況は、保存した銀行明細とアプリを開く頻度をもとに算出されます。';

  @override
  String get financeSubsUnusedBadge => '未使用';

  @override
  String get healthTopBarLabel => '分野 · 健康';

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
  String get healthPillMedication => '服薬';

  @override
  String get healthPillMeasurement => '測定';

  @override
  String get healthPillBloodwork => '血液検査';

  @override
  String get healthAddRoutineLog => 'ルーティン・記録を追加';

  @override
  String get healthStressNowLevel => '現在のストレス度';

  @override
  String get healthStressCalm => '穏やか';

  @override
  String get healthStressVeryHigh => '非常に高い';

  @override
  String get healthStressSaveNow => '今すぐ記録';

  @override
  String get healthLast24Hours => '過去24時間';

  @override
  String get healthStressLevelLabel => 'ストレス度';

  @override
  String healthStressSavedSnack(Object level) {
    return 'ストレス度$level/10を保存しました';
  }

  @override
  String get healthNewMeasurement => '新しい測定';

  @override
  String get healthMeasurementType => '測定の種類';

  @override
  String get healthMeasureWeight => '体重（kg）';

  @override
  String get healthMeasureBodyFat => '体脂肪率（%）';

  @override
  String get healthMeasureWaist => 'ウエスト（cm）';

  @override
  String get healthMeasureHip => 'ヒップ（cm）';

  @override
  String get healthMeasureChest => '胸囲（cm）';

  @override
  String get healthMeasureArm => '腕回り（cm）';

  @override
  String get healthValueLabel => '測定値';

  @override
  String get healthValueHintExample => '例：75.5';

  @override
  String get healthSaveButton => '保存';

  @override
  String get healthRecentMeasurements => '最近の測定';

  @override
  String healthMeasurementSavedSnack(Object type, Object value) {
    return '$type：$valueを保存しました';
  }

  @override
  String get healthHubSheetTitle => '健康 · ルーティン・記録を追加';

  @override
  String get healthHubSheetSubtitle => 'かんたん記録、既成テンプレート、管理機能から選びましょう。';

  @override
  String get healthQuickLog => 'かんたん記録';

  @override
  String get healthAddActivity => '活動を追加';

  @override
  String get healthAddActivitySub => '運動、食事、測定を一つのフォームで';

  @override
  String get healthReadyTemplates => '既成テンプレート';

  @override
  String get healthWorkoutPrograms => '運動プログラム';

  @override
  String get healthWorkoutProgramsSub => 'StrongLifts、PPL、Couch to 5K · 8プログラム';

  @override
  String get healthNutritionPlans => '食事プラン';

  @override
  String get healthNutritionPlansSub => '地中海式、ケト、IF、減量・増量 · 9プラン';

  @override
  String get healthHubMedsTitle => '服薬';

  @override
  String get healthHubMedsSub => '飲んだ薬と時刻を記録';

  @override
  String get healthHubStretchTitle => 'ストレッチプログラム';

  @override
  String get healthHubStretchSub => '可動域のためのルーティンを順番に';

  @override
  String get healthSupplementStacks => 'サプリメントの組み合わせ';

  @override
  String get healthSupplementStacksSub => '朝、夜、運動前 · 8種類';

  @override
  String get healthManagement => '管理';

  @override
  String get healthTrainingManagementMenu => 'トレーニング管理';

  @override
  String get healthTrainingManagementMenuSub => '計画、セット、進捗';

  @override
  String get healthNutritionManagementMenu => '栄養管理';

  @override
  String get healthNutritionManagementMenuSub => '栄養素の目標、食事テンプレート';

  @override
  String get healthMedsSupplementMenu => '薬とサプリメント';

  @override
  String get healthMedsSupplementMenuSub => '現在の服用予定';

  @override
  String get healthRoutinesMenu => 'ルーティン';

  @override
  String get healthRoutinesMenuSub => '朝・夜の手順';

  @override
  String get healthTimelineMenu => '健康のタイムライン';

  @override
  String get healthTimelineMenuSub => '出来事、節目';

  @override
  String get healthRecoveryMenu => '回復の分析';

  @override
  String get healthRecoveryMenuSub => 'HRV、睡眠、ストレス負荷';

  @override
  String get healthStressAnalyticsMenu => 'ストレスの分析';

  @override
  String get healthStressAnalyticsMenuSub => 'NASA-TLX、頻度';

  @override
  String get healthIntegrationsMenu => 'ヘルスケア連携';

  @override
  String get healthIntegrationsMenuSub => 'Appleヘルスケア／Watch／Fit';

  @override
  String get healthAnalyticsMenuSub => '相関、パフォーマンス、不足に関する分析';

  @override
  String get healthBiologyMenu => '身体とバイタル';

  @override
  String get healthBiologyMenuSub => 'バイタルの推移、血液・栄養素の検査';

  @override
  String get healthBodyMenu => '身体測定';

  @override
  String get healthBodyMenuSub => 'ウエスト、ヒップ、胸囲、腕回り';

  @override
  String get healthBloodworkMenu => '血液検査';

  @override
  String get healthBloodworkMenuSub => '検査項目、基準範囲、推移';

  @override
  String get healthWellnessScoreMenu => 'ウェルネススコア';

  @override
  String get healthWellnessScoreMenuSub => '一日のコンディションと分野別内訳';

  @override
  String get healthReadinessLabel => 'コンディション';

  @override
  String get healthStringsHealthTitle => '健康';

  @override
  String get healthStringsHealthReadiness => 'コンディション · 今日';

  @override
  String get healthStringsHealthOutOf100 => '/ 100';

  @override
  String healthStringsHealthConfidence(int pct) {
    return '信頼度 $pct%';
  }

  @override
  String get healthStringsHealthNoScore => 'スコアはまだありません。データがたまると計算されます。';

  @override
  String get healthStringsAreaTraining => 'トレーニング';

  @override
  String get healthStringsAreaTrainingSub => 'セッションと体組成';

  @override
  String get healthStringsAreaNutrition => '栄養';

  @override
  String get healthStringsAreaNutritionSub => '食事とマクロ栄養素';

  @override
  String get healthStringsAreaHydration => '水分';

  @override
  String get healthStringsAreaHydrationSub => '今日の水分と目標';

  @override
  String get healthStringsAreaSleep => '睡眠';

  @override
  String get healthStringsAreaSleepSub => '時間と規則性';

  @override
  String get healthStringsAreaMeds => '薬';

  @override
  String get healthStringsAreaMedsSub => '今日の予定';

  @override
  String get healthStringsAreaBiology => '生体データとバイタル';

  @override
  String get healthStringsAreaBiologySub => '心拍数、血圧、酸素';

  @override
  String get healthStringsAreaBloodwork => '血液検査';

  @override
  String get healthStringsAreaBloodworkSub => 'マーカーとパネル';

  @override
  String get healthStringsAreaBody => '体の測定値';

  @override
  String get healthStringsAreaBodySub => '体重、体脂肪、周囲径';

  @override
  String get healthStringsAreaStress => 'ストレスとこころ';

  @override
  String get healthStringsAreaStressSub => 'ストレスレベルと呼吸';

  @override
  String get healthStringsAreaChronic => '慢性疾患のケア';

  @override
  String get healthStringsAreaChronicSub => '薬・測定・検査をひとまとめに';

  @override
  String get healthStringsAreaTimeline => 'タイムライン';

  @override
  String get healthStringsAreaTimelineSub => '健康に関する出来事の流れ';

  @override
  String get healthStringsAreaHealthAnalytics => '健康分析';

  @override
  String get healthStringsAreaHealthAnalyticsSub => '傾向と詳しい分析';

  @override
  String healthStringsSessionsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0セッション';
  }

  @override
  String healthStringsActiveMedsValue(int n) {
    return '有効 $n件';
  }

  @override
  String get healthStringsLoading => '読み込み中';

  @override
  String get healthStringsLoadError => 'データを読み込めませんでした。';

  @override
  String get healthStringsSeeAll => 'すべての測定値';

  @override
  String get healthStringsBloodworkLink => '血液検査';

  @override
  String get healthMetricMovement => '活動';

  @override
  String get healthBiologyVitalsHeader => '身体とバイタル';

  @override
  String get healthVitalTrendsTitle => 'バイタルの推移と検査。';

  @override
  String get healthVitalTrendsHeader => 'バイタルの推移';

  @override
  String get healthBloodPanelHeader => '血液検査';

  @override
  String get healthLastBloodPanel => '最新の血液検査';

  @override
  String get healthNutrientPanelHeader => '栄養素の検査';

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
  String get healthBodyTrackingTitle => '身体の記録。';

  @override
  String get healthWeightTrend90d => '体重の推移 · 90日間';

  @override
  String get healthLast5Measurements => '直近5回の測定';

  @override
  String get healthNewMeasurementButton => '＋新しい測定';

  @override
  String get healthFromSmartScale => 'スマート体重計から取得';

  @override
  String get healthNutritionTopBarLabel => '健康 · 栄養';

  @override
  String get healthDailyNutritionHeader => '一日の栄養';

  @override
  String get healthTodaysBalanceTitle => '今日のバランス。';

  @override
  String get healthMealTimelineHeader => '食事のタイムライン';

  @override
  String get healthLowProteinWarning => 'たんぱく質の摂取量が少なめです。プロテイン飲料を検討してもよいでしょう。';

  @override
  String get healthMacroCalories => 'カロリー';

  @override
  String get healthMacroProtein => 'たんぱく質';

  @override
  String get healthMacroCarbs => '炭水化物';

  @override
  String get healthMacroFat => '脂質';

  @override
  String get healthTrainingTopBarLabel => '健康 · トレーニング';

  @override
  String get healthFitnessBodyHeader => 'フィットネスと身体';

  @override
  String get healthTrainingFormTitle => 'トレーニングと体力づくり。';

  @override
  String get healthWeeklyProgressHeader => '週間の進捗';

  @override
  String get healthSparklineSoon => 'スパークライン（近日対応）';

  @override
  String get healthTrainingProgramHeader => 'トレーニングプログラム';

  @override
  String get healthNoPlan => 'プランなし';

  @override
  String healthActiveMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes',
      one: '$minutes',
    );
    return '活動時間$_temp0分';
  }

  @override
  String get healthBodyCompositionHeader => '体組成';

  @override
  String get healthNoDataYet => 'データがまだありません。';

  @override
  String get healthStatWeight => '体重';

  @override
  String get healthStatFat => '体脂肪';

  @override
  String get healthStatMuscle => '筋肉';

  @override
  String get healthWellnessTopBarLabel => '健康 · ウェルネススコア';

  @override
  String get healthWellnessScoreTitle => 'ウェルネススコア';

  @override
  String get healthDailyReadinessSubtitle => '一日のコンディション';

  @override
  String get healthTotalWellness => '総合ウェルネス';

  @override
  String healthLowConfidenceWarning(Object percent) {
    return '信頼度が低い状態です（$percent%）。睡眠、HRV、活動の一部のデータが不足しています。';
  }

  @override
  String get healthDomainDistribution => '分野別の内訳';

  @override
  String healthScoreWindow(Object start, Object end) {
    return '過去7日間 · $start〜$end';
  }

  @override
  String healthScoreConfidencePct(Object percent) {
    return '信頼度$percent%';
  }

  @override
  String get healthScoreLoadError => '現在スコアを算出できません。';

  @override
  String get healthDimFitness => '体力';

  @override
  String get healthDimStrength => '筋力';

  @override
  String get healthDimSleep => '睡眠';

  @override
  String get healthDimNutrition => '栄養';

  @override
  String get healthDimStress => 'ストレス';

  @override
  String get healthDimCardio => '心血管・代謝';

  @override
  String get healthHowTitle => 'スコアの計算方法';

  @override
  String get healthHowShrinkage =>
      '各分野の信頼度は、記録されたデータ量に応じて決まります。信頼度の低い分野は中立値の70に近づけられ、重みも小さくなります。少ないデータだけで高いスコアが出ることを防ぎます。';

  @override
  String healthHowWeightConf(Object weight, Object confidence) {
    return '重み$weight% · 信頼度$confidence%';
  }

  @override
  String healthHowExcludedNoData(Object dim) {
    return '$dim：データ不足のため対象外';
  }

  @override
  String healthHowStrain(Object delta) {
    return '身体負荷の調整：$delta';
  }

  @override
  String healthHowAutonomic(Object delta) {
    return '回復バランスの調整：$delta';
  }

  @override
  String healthHowDataQuality(Object active, int total, Object percent) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$_temp0分野中$active分野でデータが十分です · 平均信頼度$percent%';
  }

  @override
  String get healthFactors => '要因';

  @override
  String get healthSuggestion => '提案';

  @override
  String get healthMedicalDisclaimer => '情報提供を目的とするもので、医療上の助言ではありません。';

  @override
  String get healthMedTopBarLabel => '健康 · 服薬';

  @override
  String get healthMedSupplementHeader => '薬とサプリメント';

  @override
  String get healthTodaysScheduleTitle => '今日の服用予定。';

  @override
  String get healthTodaysScheduleHeader => '今日の予定';

  @override
  String get healthNoMedsToday => '今日の服用予定はありません。';

  @override
  String get healthInteractionWarning => '相互作用の注意';

  @override
  String get healthInteractionWarningBody =>
      'マグネシウムと抗菌薬は、服用間隔が2時間以内だと相互作用が起こる場合があります。';

  @override
  String get healthSupplementStackHeader => 'サプリメントの組み合わせ';

  @override
  String get healthVitalsTopBarLabel => '健康 · バイタル';

  @override
  String get healthVitalSignalsTitle => 'バイタルの記録。';

  @override
  String get healthBloodworkTopBarLabel => '健康 · 身体 · 血液検査';

  @override
  String get healthAllMarkersTitle => 'すべての検査項目。';

  @override
  String get healthAddPanelButton => '＋検査を追加';

  @override
  String get healthDownloadPdf => 'PDFでダウンロード';

  @override
  String get healthShareWithDoctor => '医師と共有';

  @override
  String get healthBloodworkFooterHelp =>
      '検査結果のPDFをドラッグ＆ドロップするか、写真を撮影してください。AIが検査項目を自動抽出します。基準範囲は検査機関ごとに正規化されます。';

  @override
  String get healthMarkerLabel => '検査項目';

  @override
  String get healthNoteOptionalHint => 'メモ（任意）';

  @override
  String healthMarkerSavedSnack(Object marker) {
    return '$markerを保存しました';
  }

  @override
  String get healthMarkerSearchHint => '検査項目を検索…';

  @override
  String get healthMarkerNotFound => '検査項目が見つかりません';

  @override
  String get healthEnterNewValue => '新しい値を入力';

  @override
  String get healthReferenceRange => '基準範囲';

  @override
  String get bloodTrendTitle => '推移';

  @override
  String get bloodTrendSingle =>
      '推移を確認するには、少なくとも2回の検査が必要です。次回の検査後、ここに変化が表示されます。';

  @override
  String get bloodTrendLatest => '最新';

  @override
  String get bloodTrendPrevious => '前回';

  @override
  String get bloodTrendRising => '上昇';

  @override
  String get bloodTrendFalling => '低下';

  @override
  String get bloodTrendStable => '安定';

  @override
  String get bloodConsultPersistent =>
      '直近2回の検査で、この値が基準範囲外になっています。医療専門家への相談をご検討ください。';

  @override
  String get bloodConsultSevere => 'この値は基準範囲から大きく外れています。医療専門家への相談をご検討ください。';

  @override
  String get bloodConsultDisclaimer =>
      'LifeOSは診断を行いません。ここに示すのは、ご自身のデータの要約にすぎません。判断については医師にご相談ください。';

  @override
  String get healthTrainingManagementTitle => 'トレーニング管理';

  @override
  String get healthAddProgram => 'プログラムを追加';

  @override
  String get healthMedsManagementTitle => '薬とサプリメント';

  @override
  String get healthNutritionLabTitle => '栄養ラボ';

  @override
  String get healthRoutinesManagementTitle => '毎日・毎週のルーティン';

  @override
  String get healthPss10ScreenTitle => 'PSS-10質問票';

  @override
  String get healthTimelineScreenTitle => '健康のタイムライン';

  @override
  String get healthConnectScreenTitle => 'ヘルスケア連携';

  @override
  String get healthAnalyticsScreenTitle => '健康の分析';

  @override
  String homeTopBarAreas(Object date) {
    return '5つの分野 · $date';
  }

  @override
  String get homeDomainHealth => '健康';

  @override
  String get homeDomainFinance => '家計';

  @override
  String get homeDomainEducation => '学習';

  @override
  String get homeDomainLife => '暮らし';

  @override
  String get homeDomainVehicle => '車両';

  @override
  String homeVehicleWithName(Object name) {
    return '車両 · $name';
  }

  @override
  String get homeVehicleNoneAdded => '車両未登録';

  @override
  String homeVehicleService(Object date) {
    return '整備日$date';
  }

  @override
  String homeMetricSleep(Object hours) {
    return '睡眠$hours時間';
  }

  @override
  String homeMetricStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0日継続';
  }

  @override
  String get healthStringsTrainingSessions => '最近のセッション';

  @override
  String get healthStringsTrainingEmpty => 'トレーニングはまだありません。';

  @override
  String get healthStringsBodyComposition => '体組成';

  @override
  String get healthStringsBodyEmpty => '体のデータはまだありません。';

  @override
  String get healthStringsNutritionToday => '今日のバランス';

  @override
  String get healthStringsNutritionEmpty => '今日の食事はありません。';

  @override
  String get healthStringsMeals => '食事';

  @override
  String get healthStringsCalories => 'カロリー';

  @override
  String get healthStringsProtein => 'たんぱく質';

  @override
  String get healthStringsCarbs => '炭水化物';

  @override
  String get healthStringsFat => '脂質';

  @override
  String healthStringsCaloriesOfTarget(int target) {
    return '目標 $target kcal';
  }

  @override
  String get healthStringsVitals => 'バイタル';

  @override
  String get healthStringsVitalsEmpty => 'バイタルの記録はまだありません。';

  @override
  String get healthStringsMedsToday => '今日の予定';

  @override
  String get healthStringsMedsEmpty => '今日の薬はありません。';

  @override
  String get healthStringsTaken => '服用済み';

  @override
  String get healthStringsPending => '未服用';

  @override
  String get healthStringsSupplementStack => 'サプリメント一覧';

  @override
  String get healthStringsChronicTitle => '慢性疾患のケア';

  @override
  String get healthStringsChronicIntro => '定期的な薬、測定、検査の記録を1つの画面で確認できます。';

  @override
  String get healthStringsBodyTitle => '体の測定値';

  @override
  String get healthStringsBodyRecords => '記録';

  @override
  String get healthStringsBodyNone => '測定値はまだありません。';

  @override
  String get healthStringsScoreTitle => '健康スコア';

  @override
  String get healthStringsComponents => '構成要素';

  @override
  String get healthStringsHowTitle => 'スコアの計算方法';

  @override
  String get healthStringsLowConfidence => '信頼度が低く、スコアは一部のデータに基づいています。';

  @override
  String get healthStringsPssBody =>
      'PSS-10にはチャットで答えます。10個の質問を私が1つずつたずね、最後に合計をお見せして、あなたの承認を確認します。始めるには、チャットで「PSS-10をやろう」と書いてください。これは診断や医学的な解釈ではありません。';

  @override
  String get healthStringsPssSafety =>
      '気持ちがいっぱいいっぱいだったり、安全でないと感じたりする場合は、チャットで書いてください。サポートの選択肢をお見せします。緊急の場合は、お住まいの地域の緊急通報番号に電話してください。';

  @override
  String homeMetricMinutesToday(Object minutes) {
    return '今日は$minutes分';
  }

  @override
  String homeMetricTasks(Object completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return 'タスク$completed/$_temp0件';
  }

  @override
  String homeMetricAlignment(Object score) {
    return '価値観との一致$score/10';
  }

  @override
  String homeMetricHabits(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '習慣$count件',
      one: '習慣1件',
    );
    return '$_temp0';
  }

  @override
  String get lifeTopBarHome => '分野 · 暮らし';

  @override
  String get lifeTopBarHabits => '暮らし · 習慣';

  @override
  String get lifeTopBarQuarterlyPlan => '暮らし · 四半期計画';

  @override
  String get lifeTopBarGoals => '暮らし · 目標';

  @override
  String get lifeTopBarCharacter => '暮らし · 人柄';

  @override
  String get lifeTopBarMeditation => '暮らし · 瞑想';

  @override
  String get lifeTopBarBreathing => '暮らし · 呼吸';

  @override
  String get lifeTopBarVision => '暮らし · ビジョン';

  @override
  String get lifeTopBarLifestyle => '暮らし · ライフスタイル';

  @override
  String get lifeTopBarFreedom => '暮らし · 経済的自由シミュレーター';

  @override
  String get lifeTopBarGratitude => '暮らし · 感謝';

  @override
  String get lifeCenterScreenTitle => 'ライフセンター';

  @override
  String get lifePillToday => '今日';

  @override
  String get lifePillGoals => '目標';

  @override
  String get lifePillAlignment => '価値観との一致';

  @override
  String get lifePillCharacter => '人柄';

  @override
  String get lifePillVision => 'ビジョン';

  @override
  String get lifeRoleTagPsychologist => '心理学者';

  @override
  String get lifeAddLife => '暮らしの記録を追加';

  @override
  String get lifeHeroAlignmentThisMonth => '今月の価値観との一致';

  @override
  String get lifeTodayAlignmentQuestion => '今日は、自分の価値観にどのくらい沿って行動できましたか？';

  @override
  String get lifeTodayHabits => '今日の習慣';

  @override
  String get lifeTodayJournal => '今日の日記';

  @override
  String get lifeHabitsLoading => '習慣を読み込み中…';

  @override
  String get lifeNoHabitsYet => '習慣がまだありません。';

  @override
  String get lifeAddHabit => '習慣を追加';

  @override
  String get lifeGoalsLoading => '目標を読み込み中…';

  @override
  String get lifeNoActiveQuarterlyPlan => '進行中の四半期計画はありません。';

  @override
  String get lifeCreateQuarterlyPlanCta => '四半期計画を作成';

  @override
  String get lifeGoalTotal => '合計';

  @override
  String lifeGoalsSummary(int goalCount, String average, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      goalCount,
      locale: localeName,
      other: '目標$goalCount件 · 平均$average · $week/12週目',
      one: '目標1件 · 平均$average · $week/12週目',
    );
    return '$_temp0';
  }

  @override
  String get lifeThisQuarter => '今四半期';

  @override
  String get lifeMonthlyAlignmentTrend => '月間の価値観との一致の推移';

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
  String get lifeTrendFalling => '低下';

  @override
  String get lifeTrendNotEnoughData => 'データがまだ十分ではありません';

  @override
  String get lifeCharacterEmptyMessage => '日記と習慣のデータが十分に集まると、ここに人柄の傾向が表示されます。';

  @override
  String get lifeOpenCharacterFarm => '人柄ファームを開く';

  @override
  String get lifeVisionEmptyMessage =>
      '10年後のビジョンはまだ書かれていません。暮らしの各分野について、望む未来をここに描いてみましょう。';

  @override
  String get lifeOpenVisionNotebook => 'ビジョンノートを開く';

  @override
  String get lifeJournalHint => '今日はどんなことを考えていますか？';

  @override
  String get lifeSaveArrow => '保存 →';

  @override
  String get lifeJournalDefaultTitle => '日記';

  @override
  String get lifeJournalSaved => '日記を保存しました';

  @override
  String get lifeHubTitle => '暮らし · 追加';

  @override
  String get lifeHubSubtitle => '目標、テンプレート、ツールを一つのメニューから。';

  @override
  String get lifeHubSectionGoalMgmt => '目標と管理';

  @override
  String get lifeHubNewGoal => '新しい目標';

  @override
  String get lifeHubNewGoalSub => 'SMART目標を作成';

  @override
  String get lifeHubQuarterlyPlan => '四半期計画';

  @override
  String get lifeHubQuarterlyPlanSub => '12週間 · ビジョンからタスクへ';

  @override
  String get lifeHubHabits => '習慣';

  @override
  String get lifeHubHabitsSub => '記録と進捗';

  @override
  String get lifeHubLifeCenter => 'ライフセンター';

  @override
  String get lifeHubLifeCenterSub => '今日大切にしたことを記録し、価値観との一致スコアに反映';

  @override
  String get todayQuickChipLifeCenter => '＋ライフセンター';

  @override
  String get lifeHubLifestyle => 'ライフスタイル';

  @override
  String get lifeHubLifestyleSub => '日記に登場した映画、ドラマ、本、ゲーム';

  @override
  String get lifeHubTemplates => 'テンプレート一覧';

  @override
  String get lifeHubTemplatesSub => 'すべての分野の既成プログラム';

  @override
  String get lifeHubSectionTemplates => '暮らしのテンプレート';

  @override
  String get lifeHubHabitFrameworks => '習慣づくりの方法';

  @override
  String get lifeHubMeditationPrograms => '瞑想プログラム';

  @override
  String get lifeHubBreathingExercises => '呼吸エクササイズ';

  @override
  String get lifeHubGratitudeJournalTemplate => '感謝と日記';

  @override
  String get lifeHubGoalFrameworks => '目標設定の方法';

  @override
  String get lifeHubSectionTools => '暮らしのツール';

  @override
  String get lifeHubProjects => 'プロジェクト';

  @override
  String get lifeHubProjectsSub => '今四半期のプロジェクト';

  @override
  String get lifeHubCharacterFarm => '人柄ファーム';

  @override
  String get lifeHubCharacterFarmSub => '6つの特性と長期的な習慣';

  @override
  String get lifeHubVisionNotebook => 'ビジョンノート';

  @override
  String get lifeHubVisionNotebookSub => '1・3・5・10年後の夢';

  @override
  String get lifeHubFreedomSimulator => '経済的自由シミュレーター';

  @override
  String get lifeHubFreedomSimulatorSub => '不労所得と生活費をまかなえる期間';

  @override
  String get lifeHubLifeJournal => '暮らしの日記';

  @override
  String get lifeHubLifeJournalSub => '今の気持ちと一日の振り返り';

  @override
  String get lifeHubBreathingSub => '練習画面';

  @override
  String get lifeHubGratitudeJournal => '感謝の日記';

  @override
  String get lifeHubGratitudeJournalSub => '3つの感謝 · 夜の習慣';

  @override
  String get lifeHubMeditationProgramsSub => '6プログラム · 7〜30日';

  @override
  String get lifeHabitsTitle => '習慣';

  @override
  String get lifeHabitsEmptyTitle => 'まだ習慣を追加していません';

  @override
  String get lifeHabitsEmptyHint => '下の＋ボタンから始めましょう';

  @override
  String get lifeHabitsAllDone => '素晴らしい！ すべての習慣を完了しました！';

  @override
  String get lifeHabitsKeepGoing => 'その調子です。あと少し！';

  @override
  String get lifeHabitChained => '連結済み';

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
  String get lifeFreqFlexible => '柔軟に設定';

  @override
  String get lifeWeeklyTargetLabel => '週あたりの日数';

  @override
  String get lifeWeeklyTargetHint => '一日休んでも問題ありません。一週間の合計で数えます。';

  @override
  String lifeWeeklyProgress(Object done, Object target) {
    return '今週$done/$target';
  }

  @override
  String get lifeAddHabitButton => '習慣を追加';

  @override
  String get lifeQpEmptyTitle => '進行中の四半期計画はありません';

  @override
  String get lifeQpEmptyBody => '12週間の計画を作り、\n大切なことに力を注ぎましょう。';

  @override
  String get lifeQpCreateButton => '四半期計画を作成';

  @override
  String get lifeQpNotStarted => '計画はまだ始まっていません';

  @override
  String get lifeQpCompleted => '計画が完了しました';

  @override
  String get lifeQpVision => 'ビジョン';

  @override
  String get lifeQpVisionPlaceholder => 'タップして今四半期のビジョンを書く…';

  @override
  String get lifeQpAddFirstGoal => '＋ボタンから最初の目標を追加しましょう（最大4件）';

  @override
  String get lifeQpTimelineTitle => '12週間のタイムライン';

  @override
  String get lifeQpVisionStatementTitle => 'ビジョン宣言';

  @override
  String get lifeQpVisionHint => '今四半期は、どんなことに取り組みたいですか？';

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
  String get lifeModuleEducation => '学習';

  @override
  String get lifeModuleFinance => '家計';

  @override
  String get lifeModuleLife => '暮らし';

  @override
  String get lifeDeleteGoalTitle => '目標を削除';

  @override
  String get lifeCancel => 'キャンセル';

  @override
  String get lifeDelete => '削除';

  @override
  String get lifeDeletePlanTitle => '計画を削除';

  @override
  String get lifeDeletePlanConfirm => 'この四半期計画を削除してもよろしいですか？';

  @override
  String get lifeCenterDailyAlignment => '日々の価値観との一致';

  @override
  String get lifeCenterScoreEducation => '学習';

  @override
  String get lifeCenterScoreHealth => '健康';

  @override
  String get lifeCenterScoreFinance => '家計';

  @override
  String get lifeCenterScoreLifeCenter => 'ライフセンター';

  @override
  String get lifeCenterScoreSleep => '睡眠';

  @override
  String get lifeCenterLongTermQuestion => '今日は、長期目標のために何をしましたか？';

  @override
  String get lifeCenterEntryHint => '例：試験に向けて2時間勉強した、求人に3件応募した…';

  @override
  String get lifeCenterCategory => 'カテゴリ';

  @override
  String get lifeCenterAddEntry => '記録を追加';

  @override
  String get lifeCenterNoEntries => '記録がまだありません。これまでの取り組みを振り返りましょう。';

  @override
  String get lifeCenterEmptyEntryWarning => '取り組みについて何か書いてください';

  @override
  String get lifeGoalCreateTitle => '目標を作成';

  @override
  String get lifeGoalCreateSubtitle => 'SMART目標を設定';

  @override
  String get lifeGoalInfoSection => '目標の詳細';

  @override
  String get lifeGoalFieldTitle => 'タイトル';

  @override
  String get lifeGoalTitleHint => '目標の名前';

  @override
  String get lifeGoalFieldDescription => '内容';

  @override
  String get lifeGoalDescriptionHint => '目標を詳しく説明してください';

  @override
  String get lifeGoalCategory => 'カテゴリ';

  @override
  String get lifeGoalCatHealth => '健康';

  @override
  String get lifeGoalCatFinance => '家計';

  @override
  String get lifeGoalCatEducation => '学習';

  @override
  String get lifeGoalCatCareer => 'キャリア';

  @override
  String get lifeGoalCatRelationships => '人間関係';

  @override
  String get lifeGoalCatPersonalGrowth => '自己成長';

  @override
  String get lifeGoalTermType => '目標期間';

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
  String get lifeGoalUnitHint => 'km、\$、冊数など…';

  @override
  String get lifeGoalDeadline => '締め切り';

  @override
  String get lifeGoalPickDate => '日付を選択…';

  @override
  String get lifeGoalMilestones => '節目の目標';

  @override
  String get lifeGoalAddMilestone => '節目の目標を追加';

  @override
  String get lifeGoalPriority => '優先度';

  @override
  String get lifeGoalPriorityLow => '低';

  @override
  String get lifeGoalPriorityMedium => '中';

  @override
  String get lifeGoalPriorityHigh => '高';

  @override
  String get lifeGoalPriorityCritical => '最重要';

  @override
  String get lifeGoalCreateButton => '目標を作成';

  @override
  String get lifeGoalActiveGoals => '取り組み中の目標';

  @override
  String get lifeMilestoneDialogTitle => '節目の目標';

  @override
  String get lifeMilestoneNameHint => '小目標の名前';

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
  String get lifeLifestyleAddComingSoon => '近日対応：活動を追加';

  @override
  String get lifeLifestyleEmptyWatch => '映画やドラマはまだありません';

  @override
  String get lifeLifestyleEmptyRead => '本はまだありません';

  @override
  String get lifeLifestyleEmptyPlay => 'ゲームや趣味はまだありません';

  @override
  String get lifeMeditationTitle => '瞑想プログラム';

  @override
  String get lifeMeditationSubtitle => '初心者から上級者までのガイド付き練習';

  @override
  String get lifeMeditationSessions => 'セッション';

  @override
  String get lifeMeditationStart => 'プログラムを開始';

  @override
  String get lifeBreathingTitle => '呼吸タイマー。';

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
  String get lifeBreathingPatternCalm => '穏やか';

  @override
  String get lifeBreathingPatternBalance => 'バランス';

  @override
  String get lifeBreathingPatternLong => '長め';

  @override
  String get lifeBreathingPause => '一時停止';

  @override
  String get lifeBreathingResume => '再開';

  @override
  String get lifeCharacterTitle => '人柄ファーム。';

  @override
  String get lifeCharacterAvgLast30d => '過去30日間の平均';

  @override
  String get lifeCharacterFooter =>
      '人柄のスコアは、日記、習慣、家計、気分のデータの相関から自動で算出されます。手動では編集できず、日々の暮らしとともに変化します。';

  @override
  String get lifeFreedomTitle => '経済的自由まで、あとどのくらい？';

  @override
  String get lifeFreedomNetWorth => '純資産';

  @override
  String get lifeFreedomPassiveIncome => '不労所得';

  @override
  String get lifeFreedomPassiveIncomeDelta => '／月 · 配当と利息';

  @override
  String get lifeFreedomMonthlySpendLabel => '一か月に使いたい金額';

  @override
  String get lifeFreedomAssumptions => '前提条件';

  @override
  String get lifeFreedomAssumptionMonthlyDca => '毎月の積立額（DCA）';

  @override
  String get lifeFreedomAssumptionExpectedReturn => '予想年間収益率';

  @override
  String get lifeFreedomAssumptionInflation => 'インフレ率';

  @override
  String get lifeFreedomAssumptionSafeWithdrawal => '安全な取り崩し率';

  @override
  String get lifeFreedomAssumptionTargetCapital => '目標資産額';

  @override
  String get lifeFreedomDisclaimer => 'これは推計であり、投資助言ではありません。前提条件からモデルを調整できます。';

  @override
  String get lifeGratitudeTitle => '今日の感謝。';

  @override
  String get lifeGratitudePrompt => '「今日の3つの感謝…」';

  @override
  String get lifeGratitudeHint1 => '一つ目…';

  @override
  String get lifeGratitudeHint2 => '二つ目…';

  @override
  String get lifeGratitudeHint3 => '三つ目…';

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
  String get lifeVisionChipFamily => '＋家族';

  @override
  String get lifeVisionChipPlace => '＋場所';

  @override
  String get lifeVisionChipWork => '＋仕事';

  @override
  String get lifeVisionChipHabit => '＋習慣';

  @override
  String get lifeVisionChipRelationship => '＋人間関係';

  @override
  String get lifeVisionFooter => 'ビジョンは目標と価値観との一致パネルに反映されます。目標との一致を見る →';

  @override
  String get lifeProjectDetailHeader => 'プロジェクトの詳細';

  @override
  String get lifeProjectStatus => '状態';

  @override
  String get lifeProjectCompleted => '完了';

  @override
  String get lifeProjectInProgress => '進行中';

  @override
  String get lifeProjectMilestones => '節目の目標';

  @override
  String get lifeProjectRequiredResources => '必要なリソース';

  @override
  String get miscVehicleTopBarLabel => '分野 · 車両';

  @override
  String get miscVehicleHubChip => '＋給油・整備・テンプレート';

  @override
  String get miscVehiclePillToday => '今日';

  @override
  String get miscVehiclePillService => '整備';

  @override
  String get miscVehiclePillInsurance => '保険';

  @override
  String get miscVehiclePillFuel => '燃料';

  @override
  String get miscVehiclePillCost => '費用';

  @override
  String get miscVehiclePillVehicles => '車両';

  @override
  String get miscVehicleHubSheetTitle => '車両 · 追加';

  @override
  String get miscVehicleHubSheetSubtitle => '給油、整備、支出、点検テンプレートを追加します。';

  @override
  String get miscVehicleSectionQuickAdd => 'クイック追加';

  @override
  String get miscVehicleQuickFuelTitle => '給油';

  @override
  String get miscVehicleQuickFuelSub => 'リットル、料金、給油所';

  @override
  String get miscVehicleQuickServiceTitle => '整備の記録';

  @override
  String get miscVehicleQuickServiceSub => 'オイル、フィルター、部品';

  @override
  String get miscVehicleQuickExpenseTitle => '支出';

  @override
  String get miscVehicleQuickExpenseSub => '駐車料金、通行料、保険料';

  @override
  String get miscVehicleSectionTemplates => '整備テンプレート';

  @override
  String get miscVehicleTplScheduleTitle => '点検スケジュール';

  @override
  String get miscVehicleTplScheduleSub => '1万・2万・4万・6万km · 標準';

  @override
  String get miscVehicleTplByFuelTitle => '燃料の種類別';

  @override
  String get miscVehicleTplByFuelSub => 'ガソリン、ディーゼル、ハイブリッド・EV専用';

  @override
  String get miscVehicleTplSeasonalTitle => '季節の準備';

  @override
  String get miscVehicleTplSeasonalSub => '冬（10月）・夏（3月）';

  @override
  String get miscVehicleKpiConsumption => '燃費';

  @override
  String get miscVehicleKpiConsumptionSub => '過去30日間の平均';

  @override
  String get miscVehicleKpiThisMonth => '今月';

  @override
  String get miscVehicleKpiMonthly => '月間';

  @override
  String get miscVehicleKpiMonthlySub => '燃料費と整備費';

  @override
  String get miscProgramsTopBarLabel => 'プログラム';

  @override
  String get miscProgramsHeroSubtitle =>
      '複数日にわたる構成で、少しずつ変化へ。単独の習慣よりもはるかに深い変化を目指します。';

  @override
  String get miscSectionActive => '実施中';

  @override
  String get miscProgramUnknown => '不明';

  @override
  String get miscProgramsSectionLibrary => 'ライブラリ';

  @override
  String miscProgramDayCounter(Object currentDay, Object total) {
    return '$currentDay日目／$total日';
  }

  @override
  String miscProgramDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0日間';
  }

  @override
  String get miscProgramCtaActive => '実施中';

  @override
  String get miscProgramStart => 'プログラムを開始';

  @override
  String miscProgramStartedSnack(Object name) {
    return '✓「$name」プログラムを開始しました';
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
  String miscProgramDayDoneWithRoutines(Object day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ $day日目を完了 · 新しいルーティンを$_temp0件追加しました';
  }

  @override
  String miscProgramDayDone(Object day) {
    return '✓ $day日目を完了';
  }

  @override
  String miscProgramRestartedSnack(Object name) {
    return '「$name」を最初から再開しました';
  }

  @override
  String miscProgramStartedSnackDetail(Object name) {
    return '✓「$name」プログラムを開始しました';
  }

  @override
  String get miscProgramStartButton => 'プログラムを開始';

  @override
  String get miscProgramSectionDays => '日別の内容';

  @override
  String get miscProgramPauseButton => 'プログラムを一時停止';

  @override
  String miscProgramPausedSnack(Object name) {
    return '「$name」を一時停止しました。いつでも再開できます';
  }

  @override
  String get miscProgramAbandonTitle => 'プログラムを終了しますか？';

  @override
  String miscProgramAbandonBody(Object name) {
    return '「$name」を停止します。進捗は保存され、いつでも最初から再開できます。';
  }

  @override
  String get miscCancel => 'キャンセル';

  @override
  String get miscProgramAbandonConfirm => '終了する';

  @override
  String miscProgramStoppedSnack(Object name) {
    return '「$name」を停止しました';
  }

  @override
  String get miscProgramAbandonFooter => 'プログラムを終了';

  @override
  String miscProgramDayLabel(Object day) {
    return '$day日目';
  }

  @override
  String get miscProgramPausedBadge => '一時停止中';

  @override
  String miscProgramPausedBannerBody(Object name) {
    return '「$name」は一時停止中です。いつでも中断した日から再開でき、日数が失われることはありません。';
  }

  @override
  String get miscProgramResumeButton => '再開';

  @override
  String miscProgramTodayDayBadge(Object day) {
    return '今日 — $day日目';
  }

  @override
  String get miscProgramTodayDone => '今日は完了しました ✓';

  @override
  String get miscProgramCompleteToday => '今日の分を完了';

  @override
  String get miscProgramFinishedBadge => '達成済み';

  @override
  String miscProgramDaysCompleted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0日間を完了 🎉';
  }

  @override
  String get miscProgramCreateOwnRoutine => 'Smart Builderで自分のルーティンを作成';

  @override
  String get miscProgramRestartButton => 'プログラムを最初から再開';

  @override
  String miscProgramWeeklyLetterBadge(Object week) {
    return '$week週目 · あなたへの手紙';
  }

  @override
  String get miscProgramLetterPreparing => '手紙を準備中…';

  @override
  String get miscZRaporuTopBarLabel => '暮らし · Z-Report';

  @override
  String miscZRaporuReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'レポート$_temp0件';
  }

  @override
  String get miscZRaporuTitle => '一日のZ-Report';

  @override
  String get miscZRaporuSubtitle => '5分で一日を振り返る';

  @override
  String get miscZRaporuMicroTip =>
      '毎日のZ-Reportを、より継続的に！ 過去7日間に4件のレポートを送信しています。';

  @override
  String get miscZRaporuRecording => '録音中…';

  @override
  String get miscZRaporuTapToSpeak => 'タップして話す';

  @override
  String get miscZRaporuTextHint => 'または、ここに入力…';

  @override
  String get miscZRaporuExtractFields => '抽出する項目';

  @override
  String get miscZRaporuModuleHealth => '健康';

  @override
  String get miscZRaporuModuleFinance => '家計';

  @override
  String get miscZRaporuModuleEducation => '学習';

  @override
  String get miscZRaporuModuleLife => '暮らし';

  @override
  String get miscZRaporuSubmit => 'レポートを送信';

  @override
  String get miscZRaporuExtractedData => '抽出したデータ';

  @override
  String get miscZRaporuPreviousReports => '過去のレポート';

  @override
  String miscZRaporuDataExtractedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0件のデータを抽出しました';
  }

  @override
  String get miscZRaporuEnterTextOrRecord => 'テキストを入力するか、録音してください';

  @override
  String get miscZRaporuProcessing => 'レポートを処理中…';

  @override
  String get miscPaywallDisclaimerHeader => 'ご利用に関する説明';

  @override
  String get miscPaywallDisclaimerBody =>
      'サブスクリプションは各期間の終了時に自動更新され、いつでも解約できます。お支払いはApp Store／Google Playを通じて行われます。';

  @override
  String get miscPaywallRightOfWithdrawal => '契約撤回の権利';

  @override
  String get miscPaywallTermsOfUse => '利用規約';

  @override
  String get miscPaywallPrivacyNotice => 'プライバシーに関する通知';

  @override
  String get miscPaywallFree => '無料';

  @override
  String get miscPaywallProductUnavailable =>
      '現在、選択した商品をストアから取得できません。数秒後にもう一度お試しください。';

  @override
  String get miscPaywallPurchasePending => '購入は承認待ちです。確定するとお知らせします。';

  @override
  String miscPaywallRestoreFailed(Object error) {
    return '復元に失敗しました：$error';
  }

  @override
  String miscPaywallLockedTitle(Object domain) {
    return '$domainはPremium機能です';
  }

  @override
  String get miscPaywallLockedBody => 'サブスクリプションを開始すると、すべての分野と高度な分析を利用できます。';

  @override
  String get miscPaywallUpgrade => 'アップグレード';

  @override
  String get miscWeeklyTopBarLabel => '暮らし · 振り返り';

  @override
  String get miscWeeklyTitle => 'Z-Report';

  @override
  String get miscWeeklySectionEssence => '今週の大切なこと';

  @override
  String get miscWeeklyAiRoleTag => '振り返り · AI';

  @override
  String get miscWeeklySectionRetreat => '一週間の振り返り';

  @override
  String get miscErrorStateTitle => '問題が発生しました';

  @override
  String get onboardingConsentDialogTitle => '最後の確認';

  @override
  String get onboardingConsentIntro => 'LifeOSの利用開始前に、以下の内容をご確認ください。';

  @override
  String get onboardingConsentPrivacyTitle => 'プライバシーポリシーを読み、同意します';

  @override
  String get onboardingConsentPrivacyLink => 'プライバシーポリシーを読む';

  @override
  String get onboardingConsentTermsTitle => '利用規約に同意します';

  @override
  String get onboardingConsentTermsLink => '利用規約を読む';

  @override
  String get onboardingConsentAiTitle => 'AI機能を有効にする（質問はAIサービスで処理されます）';

  @override
  String get onboardingConsentAiHint =>
      '過去のデータがAIの学習に使われることはありません。後から「自分」→「プライバシー」で無効にできます。';

  @override
  String get onboardingConsentSyncTitle => 'クラウド同期（任意）';

  @override
  String get onboardingConsentSyncHint =>
      '端末間で同期するための機能です。必要がなければオフのままにしてください。';

  @override
  String get onboardingConsentCancelButton => 'キャンセル';

  @override
  String get onboardingConsentConfirmButton => '確認して開始';

  @override
  String get onboardingRecoTopBar => 'あなたへのおすすめ';

  @override
  String get onboardingRecoTitle => 'どこから始めましょうか？';

  @override
  String get onboardingRecoSubtitle => '分野を選ぶと、科学的根拠に基づく入門セットを提案します。';

  @override
  String get onboardingRecoFocusSleep => '睡眠の改善';

  @override
  String get onboardingRecoFocusFitness => '活動';

  @override
  String get onboardingRecoFocusMind => '心とストレス';

  @override
  String get onboardingRecoFocusLearning => '学習と集中';

  @override
  String get onboardingRecoFocusNutrition => '栄養';

  @override
  String get onboardingRecoFocusNewHabit => '新しい習慣';

  @override
  String get onboardingRecoSeededNote => '初期設定での回答をもとに選びました。必要に応じて変更できます。';

  @override
  String get onboardingRecoDailyTimeLabel => '一日に使える時間';

  @override
  String get onboardingRecoTimeLow => '少なめ · 5分';

  @override
  String get onboardingRecoTimeMedium => 'ほどほど · 15分';

  @override
  String get onboardingRecoTimeHigh => 'たっぷり · 45分';

  @override
  String get onboardingRecoStructureTitle => 'ガイド付きプログラムを使いたい';

  @override
  String get onboardingRecoStructureSubtitle => '複数日にわたって、段階的に取り組むプログラムを追加します。';

  @override
  String get onboardingRecoForYouLabel => 'あなたへの提案';

  @override
  String get onboardingRecoProgramLabel => 'プログラム';

  @override
  String get onboardingRecoProgramSubtitle => 'ガイド付きの取り組み';

  @override
  String get onboardingRecoRoutinesLabel => 'ルーティン';

  @override
  String get onboardingRecoAddAllButton => 'すべて追加';

  @override
  String get onboardingRecoSkip => '今はスキップ';

  @override
  String get onboardingPersonaHeaderLabel => 'ライフスタイルを選択';

  @override
  String get onboardingPersonaTitle => 'あなたについて教えてください';

  @override
  String get onboardingPersonaSubtitle =>
      '選択に合わせてダッシュボード、初期目標、AIの提案が調整され、あなたに合うLifeOSになります。';

  @override
  String get onboardingPersonaConfirmEmpty => 'ライフスタイルを選択';

  @override
  String get onboardingPersonaConfirmSelected => 'このライフスタイルにする →';

  @override
  String get onboardingPersonaAthleteTitle => 'アスリート';

  @override
  String get onboardingPersonaAthleteTagline => 'パフォーマンス、回復、トレーニング';

  @override
  String get onboardingPersonaProfessionalTitle => '社会人';

  @override
  String get onboardingPersonaProfessionalTagline => '生産性、家計、バランス';

  @override
  String get onboardingPersonaStudentTitle => '学生';

  @override
  String get onboardingPersonaStudentTagline => '学習、暗記カード、集中';

  @override
  String get onboardingPersonaParentTitle => '子育て中';

  @override
  String get onboardingPersonaParentTagline => '家族、ルーティン、計画';

  @override
  String get onboardingPersonaRetireeTitle => '退職後';

  @override
  String get onboardingPersonaRetireeTagline => '健康、交流、趣味';

  @override
  String get onboardingPersonaEntrepreneurTitle => '起業家';

  @override
  String get onboardingPersonaEntrepreneurTagline => 'OKR、指標、成長';

  @override
  String get onboardingPersonaCustomTitle => 'カスタム';

  @override
  String get onboardingPersonaCustomTagline => 'すべてのダッシュボードを有効にし、自分で設定';

  @override
  String get onboardingHealthAppBarTitle => '健康プロフィール';

  @override
  String get onboardingHealthStep1Title => '基本情報';

  @override
  String get onboardingHealthStep1Desc =>
      '基礎代謝量（BMR）と総消費エネルギー（TDEE）を正確に算出するために必要です。';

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
  String get onboardingHealthStep2Desc => '現在の持病、アレルギー、服用中の薬はありますか？';

  @override
  String get onboardingHealthAddMedicalItem => '医療情報を追加（任意）';

  @override
  String get onboardingHealthStep3Title => '主な目標';

  @override
  String get onboardingHealthStep3Desc => '何を達成したいですか？';

  @override
  String get onboardingHealthGoalCut => '体脂肪を減らす';

  @override
  String get onboardingHealthGoalBulk => '体重・筋量を増やす';

  @override
  String get onboardingHealthGoalMaintain => '現状維持';

  @override
  String get onboardingHealthGoalRecomp => '体脂肪を減らし筋量を増やす';

  @override
  String get onboardingHealthStep4Title => '活動量';

  @override
  String get onboardingHealthStep4Desc => '普段の活動量はどのくらいですか？';

  @override
  String get onboardingHealthActivitySedentary => '座りがち（1.2）';

  @override
  String get onboardingHealthActivityLight => '軽め（1.375）';

  @override
  String get onboardingHealthActivityModerate => '中程度（1.55）';

  @override
  String get onboardingHealthActivityActive => '活発（1.725）';

  @override
  String get onboardingHealthStep5Title => '食事の好み';

  @override
  String get onboardingHealthStep5Desc => '三大栄養素をどのように配分したいですか？';

  @override
  String get onboardingHealthDietBalanced => 'バランス型';

  @override
  String get onboardingHealthDietHighProtein => '高たんぱく';

  @override
  String get onboardingHealthDietLowCarb => '低炭水化物';

  @override
  String get onboardingHealthStep6Title => 'トレーニングの構成';

  @override
  String get onboardingHealthStep6Desc => '一週間のトレーニングの分け方を決めましょう。';

  @override
  String get onboardingHealthStep6Placeholder => '分割構成の下書き… 今は「次へ」をタップしてください。';

  @override
  String get onboardingHealthStep7Title => 'エクササイズの組み立て';

  @override
  String get onboardingHealthStep7Desc => '各曜日に行う種目を選びましょう。';

  @override
  String get onboardingHealthStep7Placeholder =>
      'ルーティンを組み立てましょう… 「次へ」で有酸素運動に進みます';

  @override
  String get onboardingHealthStep8Title => '有酸素運動の目標';

  @override
  String get onboardingHealthStep8Desc => '一週間の目標時間。';

  @override
  String get onboardingHealthFieldMinPerWeek => '分／週';

  @override
  String get onboardingHealthStep9Title => '水分の目標';

  @override
  String get onboardingHealthStep9Desc => '体重1kgあたり35mlをおすすめします。';

  @override
  String get onboardingHealthFieldMlPerDay => 'ml／日';

  @override
  String get onboardingHealthStep10Title => '睡眠の目標';

  @override
  String get onboardingHealthStep10Desc => '一晩7〜9時間を目指しましょう。';

  @override
  String get onboardingHealthFieldHours => '時間';

  @override
  String get onboardingHealthStep11Title => '確認してエンジンを作成';

  @override
  String get onboardingHealthStep11Desc => '算出された基準値は以下のとおりです。';

  @override
  String get onboardingHealthSummaryGoal => '目標';

  @override
  String get onboardingHealthSummaryTargetCalories => '目標カロリー';

  @override
  String get onboardingHealthSummaryProtein => 'たんぱく質';

  @override
  String get onboardingHealthSummaryFat => '脂質';

  @override
  String get onboardingHealthSummaryCarbs => '炭水化物';

  @override
  String get onboardingHealthSubmitBuilding => '作成中…';

  @override
  String get onboardingHealthSubmitButton => '設定を完了';

  @override
  String get onboardingWizardBack => '戻る';

  @override
  String get onboardingFinanceAppBarTitle => '家計の設定';

  @override
  String get onboardingFinanceSkip => 'スキップ';

  @override
  String get onboardingFinanceStep1Title => '収入の種類';

  @override
  String get onboardingFinanceStep1Subtitle => '主な収入はどのように得ていますか？';

  @override
  String get onboardingFinanceIncomeSalary => '給与';

  @override
  String get onboardingFinanceIncomeSelfEmployed => '自営業';

  @override
  String get onboardingFinanceIncomeMixed => '複数の収入源';

  @override
  String get onboardingFinancePayFreqLabel => '収入の頻度';

  @override
  String get onboardingFinancePayWeekly => '毎週';

  @override
  String get onboardingFinancePayBiweekly => '2週間ごと';

  @override
  String get onboardingFinancePayMonthly => '毎月';

  @override
  String get onboardingFinanceStep2Title => '月々の金額';

  @override
  String get onboardingFinanceStep2Subtitle => '一か月のおおよその金額を入力してください。';

  @override
  String get onboardingFinanceFieldMonthlyIncome => '月収';

  @override
  String get onboardingFinanceFieldMonthlyFixedExpense => '毎月の固定費';

  @override
  String get onboardingFinanceDailyNetBudget => '一日あたりの差引予算';

  @override
  String get onboardingFinanceStep3Title => '支払い義務';

  @override
  String get onboardingFinanceStep3Subtitle => '現在の借入や、継続的な支払い義務はありますか？';

  @override
  String get onboardingFinanceDebtNo => '借入なし';

  @override
  String get onboardingFinanceDebtYes => '借入あり';

  @override
  String get onboardingFinanceObligationLabel => '支払い義務の程度';

  @override
  String get onboardingFinanceLevelLow => '低';

  @override
  String get onboardingFinanceLevelMedium => '中';

  @override
  String get onboardingFinanceLevelHigh => '高';

  @override
  String get onboardingFinanceStep4Title => 'リスク許容度';

  @override
  String get onboardingFinanceStep4Subtitle => '投資のリスクをどの程度受け入れられますか？';

  @override
  String get onboardingFinanceRiskConservative => '保守的';

  @override
  String get onboardingFinanceRiskBalanced => 'バランス型';

  @override
  String get onboardingFinanceRiskAggressive => '積極的';

  @override
  String get onboardingFinanceHorizonLabel => '投資期間';

  @override
  String get onboardingFinanceHorizonShort => '短期（2年未満）';

  @override
  String get onboardingFinanceHorizonMedium => '中期（2〜5年）';

  @override
  String get onboardingFinanceHorizonLong => '長期（5年以上）';

  @override
  String get onboardingFinanceStep5Title => 'ポートフォリオ';

  @override
  String get onboardingFinanceStep5Subtitle =>
      '必要に応じて、現在の資産を追加してください。このステップはスキップできます。';

  @override
  String get onboardingFinanceAddAsset => '資産を追加';

  @override
  String get onboardingFinanceStep6Title => '貯蓄の目標';

  @override
  String get onboardingFinanceStep6Subtitle => 'お金に関する目標を設定しましょう。';

  @override
  String get onboardingFinanceSavingsRate => '貯蓄率';

  @override
  String get onboardingFinanceEmergencyFund => '生活防衛資金';

  @override
  String get onboardingFinanceMonthlySavings => '毎月の貯蓄額';

  @override
  String get onboardingFinanceEmergencyFundTarget => '生活防衛資金の目標額';

  @override
  String get onboardingFinanceStep7Title => '確認して作成';

  @override
  String get onboardingFinanceStep7Subtitle => '家計を管理する準備ができました。';

  @override
  String get onboardingFinanceSubmitButton => '設定を終了';

  @override
  String get onboardingFinanceSummaryIncomeType => '収入の種類';

  @override
  String get onboardingFinanceSummaryPayFreq => '収入の頻度';

  @override
  String get onboardingFinanceSummaryFixedExpense => '固定費';

  @override
  String get onboardingFinanceSummaryRiskProfile => 'リスク許容度';

  @override
  String get onboardingFinanceSummaryHorizon => '期間';

  @override
  String get onboardingFinanceSummaryAssets => '資産';

  @override
  String get onboardingFinanceSummaryTargetSavings => '貯蓄目標額';

  @override
  String get onboardingFinanceAddAssetDialogTitle => '資産を追加';

  @override
  String get onboardingFinanceAssetFieldType => '種類';

  @override
  String get onboardingFinanceAssetFieldName => '名前（任意）';

  @override
  String get onboardingFinanceDialogCancel => 'キャンセル';

  @override
  String get onboardingFinanceDialogAdd => '追加';

  @override
  String get routinesTopBarTitle => '自分のルーティン';

  @override
  String get routinesNewFab => '新しいルーティン';

  @override
  String get routinesModuleAll => 'すべて';

  @override
  String get routinesModuleHealth => '健康';

  @override
  String get routinesModuleLife => '暮らし';

  @override
  String get routinesModuleEducation => '学習';

  @override
  String get routinesModuleFinance => '家計';

  @override
  String get routinesActiveHeading => '実施中のルーティン';

  @override
  String get routinesSearchHint => 'ルーティンを検索…';

  @override
  String get routinesNoFilterMatch => '条件に合うルーティンはありません';

  @override
  String get routinesEmptyTitle => 'ルーティンがまだありません';

  @override
  String get routinesEmptySubtitle => 'テンプレートライブラリから選ぶか、最初から作成しましょう。';

  @override
  String get routinesBrowseTemplates => 'テンプレートを見る';

  @override
  String get routinesDeleteDialogTitle => 'ルーティンを削除しますか？';

  @override
  String get routinesCancel => 'キャンセル';

  @override
  String get routinesDelete => '削除';

  @override
  String get routinesGentleStreakTooltip => 'やさしい継続記録：1回までスキップできます';

  @override
  String get routinesCompleteTodayTooltip => '今日の分を完了';

  @override
  String get routinesDetailTopBarTitle => 'ルーティン';

  @override
  String get routinesPillCritical => '最重要';

  @override
  String get routinesPillGentleStreak => 'やさしい継続記録';

  @override
  String get routinesPillStrictStreak => '厳密な継続記録';

  @override
  String get routinesHeatmapSectionLabel => '過去12週間';

  @override
  String get routinesConsistencySectionLabel => '継続率 · 7日平均';

  @override
  String get routinesEditButton => '編集';

  @override
  String get routinesCompleteTodayButton => '今日の分を完了';

  @override
  String get routinesDeleteRoutineButton => 'ルーティンを削除';

  @override
  String get routinesTemplateSourceLabel => 'テンプレートの出典';

  @override
  String get routinesIdentityLabel => 'なりたい自分と理由';

  @override
  String get routinesNotesLabel => 'メモ';

  @override
  String get routinesConsistencyChartEmpty => '数日分を完了すると、ここに継続状況のグラフが表示されます。';

  @override
  String get routinesBuilderEditTopBar => '編集';

  @override
  String get routinesBuilderNewTopBar => '新しいルーティン';

  @override
  String get routinesBuilderEditHeading => 'ルーティンを編集';

  @override
  String get routinesBuilderNewHeading => '最初からルーティンを作成';

  @override
  String get routinesBuilderEditSubtitle => 'このルーティンの項目を更新します。過去の完了記録は保持されます。';

  @override
  String get routinesBuilderNewSubtitle =>
      'テンプレートを使わず、自分で作成できます。一つの画面ですべて設定できます。';

  @override
  String get routinesBuilderNameLabel => '名前';

  @override
  String get routinesBuilderNameHint => '例：朝に10分間の瞑想';

  @override
  String get routinesBuilderIdentityLabel => 'なりたい自分と理由（任意）';

  @override
  String get routinesBuilderIdentityHelp =>
      'このルーティンで、どんな自分になりたいですか？ 自分のあり方に結びついた習慣は長続きします。';

  @override
  String get routinesBuilderIdentityHint => '例：健康で自律的な人になりたい';

  @override
  String get routinesBuilderTrackTypeLabel => 'どのように記録しますか？';

  @override
  String get routinesKindCheckbox => 'チェック';

  @override
  String get routinesKindQuantity => '回数';

  @override
  String get routinesKindDuration => '時間（分）';

  @override
  String get routinesKindTargetByDate => '期限までに';

  @override
  String get routinesKindAvoid => '控える';

  @override
  String get routinesHealthSourceSteps => '歩数';

  @override
  String get routinesHealthSourceSleep => '睡眠';

  @override
  String get routinesHealthSourceWorkout => 'トレーニング';

  @override
  String get routinesModuleLifeChip => '暮らし';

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
  String get routinesBuilderNameRequiredSnack => 'ルーティンの名前を入力してください';

  @override
  String get routinesBuilderPickDaySnack => '少なくとも一つの曜日を選んでください';

  @override
  String get routinesAvoidExplainer =>
      '控えるルーティン：飲酒、画面の見すぎ、喫煙など、避けたいことを控えます。控えられた日を記録し、その日数を継続記録として数えます。';

  @override
  String get routinesTargetHint3 => '目標（例：3）';

  @override
  String get routinesUnitHintGlass => '単位（例：杯）';

  @override
  String get routinesDurationHint20 => '時間（分、例：20）';

  @override
  String get routinesTargetHint5 => '目標（例：5）';

  @override
  String get routinesUnitHintKg => '単位（例：kg）';

  @override
  String get routinesPickEndDate => '終了日を選択';

  @override
  String get routinesHealthAutoLabel => 'ヘルスデータから自動で完了（任意）';

  @override
  String get routinesHealthStepsExplainer =>
      '一日の歩数が7,000歩を超えると、Appleヘルスケア／Health Connectのデータでこのルーティンを自動的に完了にします。権限は端末上で求められます。';

  @override
  String get routinesHealthSleepExplainer =>
      '一晩の睡眠が6時間（360分）を超えると、このルーティンを自動的に完了にします。権限は端末上で求められます。';

  @override
  String get routinesHealthWorkoutExplainer =>
      'その日に運動の記録があれば、このルーティンを自動的に完了にします。権限は端末上で求められます。';

  @override
  String get routinesAreaLabel => 'どの分野ですか？';

  @override
  String get routinesFrequencyLabel => '頻度';

  @override
  String get routinesFreqDailySegment => '毎日';

  @override
  String get routinesFreqSpecificDaysSegment => '曜日を指定';

  @override
  String get routinesDescriptionLabel => '説明（任意）';

  @override
  String get routinesDescriptionHint => '例：毎日起きた直後';

  @override
  String get routinesReminderLabel => 'リマインダー';

  @override
  String get routinesReminderNone => 'リマインダーなし（追加する）';

  @override
  String routinesReminderSuggestion(Object time) {
    return '普段は$timeごろに記録しています';
  }

  @override
  String get routinesReminderUseSuggestion => '使用する';

  @override
  String get routinesCriticalLabel => '重要なルーティン';

  @override
  String get routinesCriticalSub => 'このルーティンをスキップすると、その日は「半分達成」として評価されます';

  @override
  String get routinesGentleStreakLabel => 'やさしい継続記録';

  @override
  String get routinesGentleStreakSub =>
      'オン：1回までスキップ可能。オフ：厳密に記録し、一度休むと継続日数がリセットされます。';

  @override
  String get routinesSaveChangesButton => '変更を保存';

  @override
  String get routinesSaveRoutineButton => 'ルーティンを保存';

  @override
  String get routinesInsightsTopBar => '分析';

  @override
  String get routinesInsightsEmpty =>
      'ルーティンがまだありません。追加して何度か完了すると、ここに分析が表示されます。';

  @override
  String get routinesInsightsHeading => 'ルーティンの分析';

  @override
  String get routinesStatActive => '実施中のルーティン';

  @override
  String get routinesStatTotalCompletions => '完了回数の合計';

  @override
  String get routinesStatLast30 => '過去30日間';

  @override
  String get routinesStatConsistency => '継続率';

  @override
  String get routinesInsightMostConsistent => '最も継続できているもの';

  @override
  String get routinesInsightStrongestWeekday => '最も取り組めている曜日';

  @override
  String get routinesModuleBreakdownLabel => 'モジュール別の内訳';

  @override
  String get routinesHealthSectionLabel => '健康';

  @override
  String get routinesHealthSyncDescription =>
      'Appleヘルスケア／Health Connectから歩数、睡眠、運動のデータを読み取り、対応するルーティンを自動で完了にします。権限は端末上で求められます。';

  @override
  String get routinesHealthSyncFailed => 'ヘルスデータを読み取れませんでした。端末上で権限の許可が必要です。';

  @override
  String get routinesHealthSyncNoMatch => '完了にできる、対応するヘルスデータが見つかりませんでした。';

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
  String get routinesValueCheckInInvalidNumber => '有効な数値を入力';

  @override
  String get routinesValueCheckInCancel => 'キャンセル';

  @override
  String get routinesSaveButton => '保存';

  @override
  String get routinesTodaySectionLabel => '自分のルーティン';

  @override
  String get routinesTodaySeeAll => 'すべて見る';

  @override
  String get routinesTodayEmptyTitle => 'ルーティンがまだありません';

  @override
  String get routinesTodayEmptySubtitle => 'テンプレートライブラリから選ぶか、自分のルーティンを作成しましょう';

  @override
  String get routinesTodayGentleStreakTooltip => 'やさしい継続記録';

  @override
  String get routinesTodayCompleteTooltip => '完了にする';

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
  String get settingsHeroTitle => '自分。';

  @override
  String get settingsSectionProfile => 'プロフィール';

  @override
  String get settingsRowIdentityTitle => '自分について';

  @override
  String get settingsRowIdentitySub => '身体情報、目標、睡眠時間帯';

  @override
  String get settingsRowArchivedCategoriesTitle => 'アーカイブしたカテゴリ';

  @override
  String get settingsRowArchivedCategoriesSub => 'アーカイブしたものを確認・復元';

  @override
  String get settingsRowMentorPersonaTitle => 'メンターの話し方';

  @override
  String get settingsRowMentorPersonaSub => 'AIコーチングの口調を選択';

  @override
  String get settingsRowAiMemoryTitle => 'AIメモリー';

  @override
  String get settingsRowAiMemorySub => 'AIが覚えているあなたの情報';

  @override
  String get settingsRowRoutinesTitle => '自分のルーティン';

  @override
  String get settingsRowRoutinesSub => '実施中のルーティンを確認・完了・編集';

  @override
  String get settingsRowInsightsTitle => '分析';

  @override
  String get settingsRowInsightsSub => '継続率、最も安定したルーティン、モジュール別内訳';

  @override
  String get settingsRowBrainSetupTitle => 'Brainセットアップ';

  @override
  String get settingsRowBrainSetupSub => '健康プロフィール、今となりたい自分、目標をBrainに登録';

  @override
  String get settingsRowBrainInsightsTitle => 'Brainの分析';

  @override
  String get settingsRowBrainInsightsSub => '分野をまたぐパターンと、自分についての質問';

  @override
  String get settingsRowZReportTitle => 'Z-Report（毎日）';

  @override
  String get settingsRowZReportSub => '毎晩、音声やテキストで一日の内容をBrainに記録';

  @override
  String get settingsRowBrainSettingsTitle => 'Brainの設定';

  @override
  String get settingsRowBrainSettingsSub => 'プライバシー、Brainのリセット';

  @override
  String get settingsRowProgramsTitle => 'プログラム';

  @override
  String get settingsRowProgramsSub => '複数日にわたるプログラム — 21日間の朝のリセットなど';

  @override
  String get settingsSectionFinance => '家計';

  @override
  String get settingsRowCategoryRulesTitle => 'カテゴリ自動設定ルール';

  @override
  String get settingsRowCategoryRulesSub => '支払先からカテゴリを設定';

  @override
  String get settingsRowSubscriptionsTitle => 'サブスクリプション';

  @override
  String get settingsRowSubscriptionsSub => '利用中・未使用のサブスクリプションを管理';

  @override
  String get settingsSectionAccount => 'アカウント';

  @override
  String get settingsRowSignInTitle => 'ログイン・新規登録';

  @override
  String get settingsRowSignInSub => 'クラウド同期を利用';

  @override
  String get settingsRowSignOutTitle => 'ログアウト';

  @override
  String get settingsRowSignOutSub => 'この端末でのクラウド同期を停止';

  @override
  String get settingsSignOutDialogTitle => 'ログアウトしますか？';

  @override
  String get settingsSignOutDialogBody =>
      '端末内のデータはこの端末に残ります。再度ログインするまでクラウド同期は一時停止します。';

  @override
  String get settingsSignedOutSnack => 'ログアウトしました。';

  @override
  String get settingsSignedOutRemoteUnconfirmedSnack =>
      'この端末からログアウトしました。サーバー上のセッションの無効化は確認できませんでした。';

  @override
  String get settingsSignOutProviderBlockedSnack =>
      '提供元の認証情報を削除できませんでした。もう一度ログアウトしてください。';

  @override
  String get settingsRowPlansTitle => 'プラン・アップグレード';

  @override
  String get settingsRowPlansSub => '無料／Premium — ストアの選択肢';

  @override
  String get settingsSectionData => 'データ';

  @override
  String get settingsRowCategoriesTitle => 'カテゴリ';

  @override
  String get settingsRowCategoriesSub => '使用中・アーカイブ済みの記録カテゴリ';

  @override
  String get settingsRowTrackersTitle => 'カスタム測定';

  @override
  String get settingsRowTrackersSub => '自分の指標で、さまざまなことを毎日記録';

  @override
  String get settingsRowTemplateLibraryTitle => 'テンプレートライブラリ';

  @override
  String get settingsRowTemplateLibrarySub => '60種類以上の既成プラン · 運動、栄養、家計、習慣';

  @override
  String get settingsRowSyncNowTitle => '今すぐ同期';

  @override
  String get settingsRowSyncNowSub => 'クラウドと手動で同期';

  @override
  String get settingsSyncStartedSnack => '同期を開始しました。';

  @override
  String get settingsSyncDoneSnack => '同期が完了しました。データは最新の状態です。';

  @override
  String get settingsSyncHeldSub => '保留中のレコードがあります — タップして確認';

  @override
  String get settingsSyncHeldDialogTitle => '保留中のレコード';

  @override
  String get settingsSyncHeldDialogBody =>
      'この端末は30日以上オフラインだったため、サーバーに存在しないレコードはアップロードしていません。別の端末で削除された可能性があります。再同期では、まずこの端末にバックアップを保存し、サーバーの全状態を読み込み（サーバーが優先され、削除済みは削除のまま）、未送信の変更を再送します。他で削除されたレコードへの変更は破棄されます。';

  @override
  String get settingsSyncResyncAction => '再同期';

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
    return '再同期が完了しました：$_temp0件の変更を再送し、$_temp1件はレコードが他で削除されていたため破棄しました。バックアップはこの端末に残ります。';
  }

  @override
  String get syncBackupsTitle => '同期バックアップ';

  @override
  String get syncBackupsIntro =>
      '再同期の前に、未送信の変更と保留中のレコードがこの端末に保存されます。復元すると書き戻して再送信します。バックアップは残ります。';

  @override
  String get syncBackupsEmpty => 'バックアップはまだありません。最初の再同期でここに表示されます。';

  @override
  String syncBackupsRunTitle(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$when · $_temp0 件';
  }

  @override
  String syncBackupsMore(Object count) {
    return '他 $count 件';
  }

  @override
  String get syncBackupsRestoreAction => '復元';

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
    return '$_temp0 件を復元、$_temp1 件をスキップ（完全に削除済み、または測定なし）。';
  }

  @override
  String get syncBackupsConfirmBody =>
      '復元すると、これらのレコードの現在のバージョンがこの端末で、同期後は他の端末でも上書きされます。続けますか？';

  @override
  String get settingsSyncBackupsRowTitle => '同期バックアップ';

  @override
  String get settingsSyncBackupsRowSub => '再同期の前に保存されたレコード';

  @override
  String get settingsSyncQuotaSnack =>
      'クラウドの容量がいっぱいです。新しい記録と長くなった変更はこの端末にだけ残ります。空きを作るには、アーカイブセンターでカテゴリを完全に削除してください。ほかの端末での変更は引き続き届きます。';

  @override
  String get settingsSyncTooLargeSnack =>
      '1 件の記録が大きすぎて同期できません。この記録はこの端末に残り、ほかの記録の同期を妨げません。';

  @override
  String get settingsSyncQuotaRowSub => 'クラウド容量がいっぱい：新しい記録はこの端末に残ります';

  @override
  String get settingsSyncPausedSub => '同期はこちら側で一時停止中です。データはこの端末に安全に保存されています';

  @override
  String get settingsSyncPausedSnack =>
      '同期はこちら側でしばらく一時停止しています。データはこの端末に安全に保存されており、何も失われていません。後で自動的に再開します。';

  @override
  String get syncReviewTitle => '2台のデバイスで変更';

  @override
  String syncReviewRowSub(int count) {
    return '確認待ち：$count';
  }

  @override
  String get syncReviewIntro =>
      '2台のデバイスが同じ記録を変更したか、このデバイスが自分の版を読み取れませんでした。有効な版が先に表示されます。もう一方の版はここに残り、確認してから30日後に削除されます。';

  @override
  String get syncReviewClock =>
      'どちらが後かはデバイスの時計で決まります。時計がずれていると、誤った版が有効になることがあります。';

  @override
  String get syncReviewSeenBefore => '確認済み';

  @override
  String get syncReviewMore => '2つの版は、アイコン、色、頻度など、ここに表示されない部分も異なります。';

  @override
  String get syncReviewEmpty => '確認するものはありません。';

  @override
  String get syncReviewCounts => 'この版が有効';

  @override
  String get syncReviewOther => 'この版は無効';

  @override
  String get syncReviewThisDevice => 'このデバイス';

  @override
  String get syncReviewOtherDevice => '別のデバイス';

  @override
  String get syncReviewDeleted => '削除済み';

  @override
  String get syncReviewSeen => '確認しました';

  @override
  String syncReviewDropped(int count) {
    return 'リストがいっぱいで残っていない古い版：$count';
  }

  @override
  String syncRefusedUpdateApp(int count) {
    return '新しいバージョンのLifeOSで保存：$count。表示するにはアプリを更新してください。';
  }

  @override
  String syncRefusedTryAgain(int count) {
    return '読み取れませんでした：$count。サーバーに残っており、もう一度試します。';
  }

  @override
  String get syncRefusedNotYours => '別のアカウントの記録は表示しませんでした。';

  @override
  String get syncUpdateAppSnack =>
      '同期が完了しました。一部の記録には新しいバージョンのLifeOSが必要です。アプリを更新してください。';

  @override
  String get settingsRowExportTitle => '書き出し';

  @override
  String get settingsRowExportSub => 'JSON／CSVをダウンロード';

  @override
  String get settingsRowDoctorReportTitle => '医師向けレポート（PDF）';

  @override
  String get settingsRowDoctorReportSub => '健康データのわかりやすい要約を共有';

  @override
  String get doctorReportPeriodTitle => 'レポートの対象期間';

  @override
  String get doctorReportPeriod7 => '過去7日間';

  @override
  String get doctorReportPeriod30 => '過去30日間';

  @override
  String get doctorReportPeriod90 => '過去90日間';

  @override
  String get doctorReportNote =>
      '医療専門家と共有しやすいよう、PDFは英語で作成されます。自分で共有を選ばない限り、データが端末の外に出ることはありません。';

  @override
  String get doctorReportGenerate => '作成して共有';

  @override
  String get settingsRowBackupTitle => 'バックアップ';

  @override
  String get settingsRowBackupSub => '端末内の一部データのバックアップ';

  @override
  String get settingsRowArchiveTitle => 'アーカイブ';

  @override
  String get settingsRowArchiveSub => 'すべての月次レポート';

  @override
  String get settingsSectionDiagnostics => '診断情報';

  @override
  String get settingsRowDiagnosticsTitle => '診断情報';

  @override
  String get settingsRowDiagnosticsSub => 'アプリの状態ログ、クラッシュレポート';

  @override
  String get settingsRowHealthLogsTitle => 'アプリ状態ログ';

  @override
  String get settingsRowHealthLogsSub => 'アプリの詳しい状態の記録';

  @override
  String get settingsRowPrivacyTitle => 'プライバシー';

  @override
  String get settingsRowPrivacySub => 'データ管理と任意のクラッシュレポート';

  @override
  String get settingsRowPrivacyPolicyTitle => 'プライバシーポリシー';

  @override
  String get settingsRowPrivacyPolicySub => 'データの利用、GDPR、KVKK';

  @override
  String get settingsRowTermsTitle => '利用規約';

  @override
  String get settingsRowTermsSub => '利用条件、サブスクリプションの規則';

  @override
  String get settingsSectionAccountActions => 'アカウント操作';

  @override
  String get settingsRowDeleteAccountTitle => 'アカウントを完全に削除';

  @override
  String get settingsRowDeleteAccountSub =>
      'オンラインでの削除をリクエストし、この端末にあるこのアカウントのデータを消去します。';

  @override
  String get settingsAppFooter => 'LifeOS · オフラインを基本とする、個人の暮らしのためのOS。';

  @override
  String get settingsDeleteDialogTitle => 'アカウントを削除';

  @override
  String get settingsDeleteConfirmWord => 'DELETE';

  @override
  String get settingsDeleteDialogIntro => 'アカウントを削除すると、次の処理が行われます。';

  @override
  String get settingsDeleteDialogBulletData =>
      '• アプリはまずサーバーにオンラインアカウントと同期済みの記録の削除を依頼します。サーバーが削除を確認した後でのみ、このデバイス上のこのアカウントのデータを消去します。このスマートフォンのゲスト領域や他のアカウントは残ります。ほかに誰もデータを持っていない場合は、スマートフォン内のすべてが消去され、セットアップから再起動します。アプリがこれを確認できない場合は、このアカウントのデータだけを消去します。どのアカウントにも属さない旧バージョンのアプリのファイルは、ほかの人がスマートフォンを使っている間は残ります。削除に失敗した場合、または確認できなかった場合、このデバイスの記録は何も消去されません（外部データサービス用にご自身で入力したキーは先に削除されます）。何が残っているかが表示され、もう一度試せます。';

  @override
  String get settingsDeleteDialogBulletSubscription =>
      '• 有効なサブスクリプションがある場合は、App Store／Playで別途解約する必要があります。';

  @override
  String get settingsDeleteDialogBulletIrreversible => '• この操作は取り消せません。';

  @override
  String get settingsDeleteConfirmPrompt => '確認のため、下に「DELETE」と入力してください。';

  @override
  String get settingsCancelButton => 'キャンセル';

  @override
  String get settingsDeleteAccountButton => 'アカウントを削除する';

  @override
  String get settingsRemoteDeletionUnconfirmedTitle => 'オンラインのアカウント削除を確認できません';

  @override
  String get settingsRemoteDeletionUnconfirmedBody =>
      'この端末のデータは消去されました。オンラインのアカウントとクラウドデータの削除は確認できず、残っている可能性があります。再度ログインして削除をリクエストするか、プライバシーポリシーに記載された窓口にお問い合わせください。';

  @override
  String get settingsAccountDeletedSnack => 'アカウントを削除しました。ログアウト中…';

  @override
  String settingsAccountDeleteFailedSnack(Object error) {
    return 'アカウントを削除できませんでした：$error';
  }

  @override
  String get settingsDialogDismissButton => '閉じる';

  @override
  String get settingsDialogConfirmButton => 'OK';

  @override
  String get settingsDomainFinance => '家計';

  @override
  String get settingsDomainLife => '暮らし';

  @override
  String get settingsDomainHealth => '健康';

  @override
  String get settingsDomainVehicle => '車両';

  @override
  String get settingsDomainCalendar => 'カレンダー';

  @override
  String get settingsDomainEducation => '学習';

  @override
  String get settingsMemoryHero => 'AIが覚えていること。';

  @override
  String settingsMemoryFactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '保存済みの情報$_temp0件';
  }

  @override
  String get settingsMemoryComposerHint => '新しい情報を追加…';

  @override
  String get settingsMemorySaveUnconfirmed => '保存を確認できませんでした。入力内容はそのまま残しています。';

  @override
  String get settingsMemoryDeleteUnconfirmed => '削除を確認できませんでした。';

  @override
  String get settingsMemoryAddPreviewNoAi => 'カテゴリを設定せず、入力したとおりに保存します。';

  @override
  String settingsMemoryFilterAll(Object count) {
    return 'すべて · $count';
  }

  @override
  String settingsMemoryFilterHealth(Object count) {
    return '健康 · $count';
  }

  @override
  String settingsMemoryFilterFinance(Object count) {
    return '家計 · $count';
  }

  @override
  String settingsMemoryFilterEducation(Object count) {
    return '学習 · $count';
  }

  @override
  String settingsMemoryFilterLife(Object count) {
    return '暮らし · $count';
  }

  @override
  String settingsMemoryFilterVehicle(Object count) {
    return '車両 · $count';
  }

  @override
  String get settingsMemoryFooter => '保存したメモです。ここで追加・削除できます。';

  @override
  String get settingsMemoryCategoriesTitle => 'メモリーが学べること';

  @override
  String get settingsMemoryCategoriesSub =>
      '確認済みの記録から学びます。カテゴリをオフにすると、そこから学んだ内容は削除されます。';

  @override
  String get settingsMemoryCategoryRelationships => '人間関係';

  @override
  String get settingsMemoryLearning => '記録から学ぶ';

  @override
  String get settingsMemoryCategoryUnanswered =>
      'まだ回答していません。オンにするまで、ここからは何も学びません。';

  @override
  String get settingsMemoryReset => 'メモリーをリセット';

  @override
  String get settingsMemoryResetConfirm =>
      'メモリーに保存された内容をすべて消去しますか？学んだパターンが自動で戻ることはありません。';

  @override
  String get settingsMemoryDerivedMeta => '記録から学習 · その記録を削除すると削除されます';

  @override
  String get mentorNoticeTitle => 'あなたのメンター';

  @override
  String get mentorNoticeBody => '記録から気づいたことがあります。アプリを開いて「インサイト」をご覧ください。';

  @override
  String get settingsMentorNoticeTitle => 'メンター通知';

  @override
  String get settingsMentorNoticeSub =>
      '確認済みの記録から気づいたことがあるときに届く短いメモです。内容と出典はアプリで読めます。根拠がない日は送りません。「毎日」を選んでいてルーティンのリマインダーがある場合は、別に届かず、その中に含まれます。';

  @override
  String get settingsMentorNoticeDaily => '毎日';

  @override
  String get settingsMentorNoticeWeekly => '毎週';

  @override
  String get settingsMentorNoticeOff => 'オフ';

  @override
  String get mentorAskSectionLabel => '記録にきく';

  @override
  String get mentorAskHelper => '答えは確認済みの記録だけから作り、下に出典を示します。オフラインで動きます。';

  @override
  String get mentorAskHint => '例：睡眠はどう？';

  @override
  String get mentorAskButton => 'きく';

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
    return '$label：直近7日の平均 $recent（$_temp0日）、その前の30日は $baseline（$_temp1日）。';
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
    return '$label：直近7日の平均 $recent（$_temp0日）。比較できる以前の記録はありません。';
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
    return '$label：直近7日の記録なし。その前の30日の平均 $baseline（$_temp0日）。';
  }

  @override
  String mentorAnswerMetricStale(String label) {
    return '$label：直近37日の記録はありません。';
  }

  @override
  String mentorAnswerSource(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '出典：$_temp0日分の記録。傾向は原因ではありません。';
  }

  @override
  String mentorAnswerNotUnderstood(String list) {
    return 'この質問を記録に結びつけられませんでした。記録がある項目：$list。';
  }

  @override
  String get mentorAnswerNoRecords => '答えられる記録がまだありません。';

  @override
  String get peopleSuggestLabel => '人物カードにリンク（任意）';

  @override
  String get peopleTitle => '人物';

  @override
  String get peopleSettingsSub => '人物カード（この端末のみ）';

  @override
  String get peopleIntro =>
      '誰かについて書いたとき、確認画面でその人をカードにリンクできます。カードはこの端末に残り、送信されることはありません。';

  @override
  String get peopleEmpty => '人物カードはまだありません。';

  @override
  String get peopleOff => 'メモリー設定で人間関係がオフのため、人物カードは非表示で、名前の提案もしません。';

  @override
  String peopleMentionCount(int count) {
    return '言及：$count';
  }

  @override
  String peopleLastSeen(String date) {
    return '最終：$date';
  }

  @override
  String get peopleDeleteTitle => 'このカードを削除しますか？';

  @override
  String get peopleDeleteBody => 'カードとリンクが削除されます。メモはそのまま残ります。';

  @override
  String get relatedRecordsTitle => '関連する記録';

  @override
  String onThisDayTitle(String date) {
    return '1年前の今日 · $date';
  }

  @override
  String get onThisDaySource => '出典：その日の確認済みの記録。';

  @override
  String get onThisDayShowFeelings => 'その日の気分を表示';

  @override
  String memoryAddedLine(String sentence) {
    return 'メモリーに追加：$sentence';
  }

  @override
  String get memoryAddedUndo => '取り消す';

  @override
  String memoryProposalLine(String sentence) {
    return 'メモリーに残しますか？$sentence';
  }

  @override
  String get memoryProposalKeep => '残す';

  @override
  String get memoryProposalNo => 'いいえ';

  @override
  String get memoryFactPending => '提案中。残すまでメモリーには入りません';

  @override
  String get memoryFactUnsupported => '数値がもう裏付けていません · 使用していません';

  @override
  String get memoryFactKept => 'あなたの記録から学習 · メモリーに保存済み。ここで削除できます';

  @override
  String get memoryChatKnowsNothing => 'まだあなたについて何も学んでいません。';

  @override
  String get memoryChatKnows => 'あなたについて知っていること：';

  @override
  String memoryChatForgetAsk(String fact) {
    return 'これを忘れますか？「$fact」';
  }

  @override
  String memoryChatCorrectAsk(String fact, String words) {
    return '「$fact」を「$words」に変更しますか？';
  }

  @override
  String get memoryChatChoose => '当てはまるものが複数あります。どれのことですか？';

  @override
  String get memoryChatDone => '完了しました。変更はメモリー画面に表示されます。';

  @override
  String get memoryChatNotFound => 'この言葉に当てはまるものはありません。何も変わっていません。';

  @override
  String get memoryChatFailed => '保存できませんでした。何も変わっていません。';

  @override
  String get memoryChatUnchanged => 'わかりました。何も変わっていません。';

  @override
  String get memoryChatForget => '忘れる';

  @override
  String get memoryChatChange => '変更';

  @override
  String get settingsMentorSaveButton => '話し方を選択';

  @override
  String get settingsMentorSectionLabel => 'メンターの話し方';

  @override
  String get settingsMentorIntroQuote => '話し方を選びましょう。各スタイルの例を下に示しています。';

  @override
  String get settingsMentorPersonaCalmName => '穏やかなコーチ';

  @override
  String get settingsMentorPersonaToughName => '厳しいコーチ';

  @override
  String get settingsMentorPersonaStoicName => 'ストア派の賢者';

  @override
  String get settingsMentorFooter => 'スタイルをタップして選択してください。ここでいつでも変更できます。';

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
  String get settingsProfileFieldHeight => '身長（cm）';

  @override
  String get settingsProfileFieldWeight => '体重（kg）';

  @override
  String get settingsProfileGenderMale => '男性';

  @override
  String get settingsProfileGenderFemale => '女性';

  @override
  String get settingsProfileGenderOther => 'その他';

  @override
  String get settingsProfileFieldBloodType => '血液型';

  @override
  String get settingsProfileFieldChronicDiseases => '慢性疾患';

  @override
  String get settingsProfileFieldAllergies => 'アレルギー';

  @override
  String get settingsProfileAllergiesHint => 'カンマで区切ってください';

  @override
  String get settingsProfileSectionGoals => '目標';

  @override
  String get settingsProfileGoalDailyCalories => '一日のカロリー';

  @override
  String get settingsProfileGoalDailyWater => '一日の水分量';

  @override
  String get settingsProfileGoalSleep => '睡眠の目標';

  @override
  String get settingsProfileGoalWeeklyExercise => '一週間の運動';

  @override
  String get settingsProfileGoalMonthlySavings => '毎月の貯蓄額';

  @override
  String get settingsProfileGoalYearlyReading => '年間の読書';

  @override
  String get settingsProfileUnitHours => '時間';

  @override
  String get settingsProfileUnitDays => '日';

  @override
  String get settingsProfileUnitBooks => '冊';

  @override
  String get settingsProfileSectionPreferences => '環境設定';

  @override
  String get settingsProfileFieldLanguage => '言語';

  @override
  String get settingsProfileFieldTheme => 'テーマ';

  @override
  String get settingsProfileUpdateButton => 'プロフィールを更新';

  @override
  String get settingsProfileUpdatedSnack => 'プロフィールを更新しました';

  @override
  String get todayDomainFinance => '家計';

  @override
  String get todayDomainEducation => '学習';

  @override
  String get todayDomainLife => '暮らし';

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
  String todayStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0日間';
  }

  @override
  String get todaySectionQuickAdd => 'クイック追加';

  @override
  String get todayQuickChipWeight => '＋体重';

  @override
  String get todayQuickChipMeal => '＋食事';

  @override
  String get todayQuickChipTransaction => '＋取引';

  @override
  String get todayQuickChipPomodoro => '＋ポモドーロ';

  @override
  String get todayQuickChipMood => '＋気分';

  @override
  String get todayQuickChipKm => '＋走行距離';

  @override
  String get todaySectionJournal => '日記';

  @override
  String get todayJournalHint => '今日はどんなことを考えていますか？';

  @override
  String get todayJournalSave => '保存 →';

  @override
  String get todayJournalDefaultTitle => '日記';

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
  String get todayTabAreas => '見つける';

  @override
  String discoverAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0件の分野';
  }

  @override
  String get discoverAskInChat => 'チャットで質問';

  @override
  String get discoverNotMedical => 'これは医療上のアドバイスではありません。';

  @override
  String get discoverNotInvestment => '投資アドバイスではありません。';

  @override
  String get discoverLensesTitle => '見つけるレンズ';

  @override
  String get discoverLensEducationWorkTitle => '学習と仕事';

  @override
  String get discoverLensLifeQuestion => '目標、ルーティン、大切な日付';

  @override
  String get discoverLensFinanceQuestion => '今後30日間、お金はどこへ向かう？';

  @override
  String get discoverLensHealthQuestion => 'オンにした健康シグナルだけ';

  @override
  String get discoverLensEducationWorkQuestion => '集中と学習のプラン';

  @override
  String get discoverLensAssetsQuestion => '保証、保険、メンテナンス';

  @override
  String get todayTabInsights => '分析';

  @override
  String get todayTabMe => '自分';

  @override
  String get todayHowComputedHeader => '計算方法';

  @override
  String get todaySleepTitle => '睡眠';

  @override
  String get todaySleepManualEntryHeader => '睡眠を手動入力';

  @override
  String get todaySleepBedtime => '就床時刻';

  @override
  String get todaySleepWaketime => '起床時刻';

  @override
  String get todaySleepSol => '入眠潜時（SOL）';

  @override
  String get todaySleepWaso => '入眠後覚醒時間（WASO）';

  @override
  String todayMinutesShort(Object count) {
    return '$count分';
  }

  @override
  String get todaySleepSave => '睡眠データを保存';

  @override
  String get todaySaved => '保存済み';

  @override
  String get todaySectionLast7Days => '過去7日間';

  @override
  String get todayStressTitle => 'ストレス';

  @override
  String get todayStressFactorBreakdownHeader => '要因の内訳';

  @override
  String get todayStressManualInputsHeader => '手動入力（任意）';

  @override
  String get todayStressInputRmssd => 'HRV RMSSD（ms）';

  @override
  String get todayStressInputRestingHr => '安静時心拍数（bpm）';

  @override
  String get todayStressInputNasaTlx => 'NASA-TLX（0〜100）';

  @override
  String get todayStressSave => 'ストレススコアを保存';

  @override
  String get todayStressFactorDefaultSuffix => '（初期値）';

  @override
  String get todayDietTitle => '栄養';

  @override
  String todayDietRemainingKcal(Object kcal) {
    return '残り${kcal}kcal';
  }

  @override
  String get todayDietCustomFoodHeader => '食品を自分で追加';

  @override
  String get todayDietFoodNameHint => '食品名';

  @override
  String get todayAddButton => '追加';

  @override
  String get todayHydrationGoalTitle => '一日の水分目標';

  @override
  String get todayHydrationTitle => '水分補給';

  @override
  String get todaySectionQuickAddShort => 'クイック追加';

  @override
  String get todayHydrationCustomMlHint => '水分量を指定（ml）';

  @override
  String get todayHydrationTodaysLogHeader => '今日の記録';

  @override
  String todayHydrationRecordCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '記録$count件',
      one: '記録1件',
    );
    return '$_temp0';
  }

  @override
  String get todayHydrationEmpty => '記録がまだありません。';

  @override
  String get todayMedsTitle => '薬とサプリメント';

  @override
  String todayMedsTakenCount(Object taken, Object total) {
    return '$taken／$total服用済み';
  }

  @override
  String todayMedsRemainingCount(Object count) {
    return '残り$count件';
  }

  @override
  String get todayMedsGroupMeds => '薬';

  @override
  String get todayMedsGroupSupplements => 'サプリメント';

  @override
  String todayMedsMissingHeader(Object count) {
    return '今日の未服用（$count件）';
  }

  @override
  String get todayMedsTaken => '服用済み';

  @override
  String get todayMedsTapToTake => 'タップして服用を記録';

  @override
  String get todayMoodTitle => '気分の記録';

  @override
  String get todayMoodEnergyLevel => '活力の程度';

  @override
  String get todayMoodAnxietyLevel => '不安の程度';

  @override
  String get todayMoodEmotionsHeader => '感情';

  @override
  String get todayMoodStressTriggersHeader => 'ストレスのきっかけ';

  @override
  String get todayMoodGratitudeHeader => '今日は何に感謝していますか？';

  @override
  String get todayMoodGratitudeHint => '感謝のメモ…';

  @override
  String get todayMoodJournalNoteHeader => '日記のメモ';

  @override
  String get todayMoodJournalNoteHint => '今日はどんな一日でしたか…';

  @override
  String get todayMoodSelectorHeader => '今日の気分はいかがですか？';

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
  String get todayCardioCustomMinutesHint => '時間を指定（分）';

  @override
  String get todaySaveButtonAlt => '保存';

  @override
  String get todayWorkoutTitle => 'トレーニング';

  @override
  String get todayWorkoutRestDay => '休養日 — トレーニングはありません。';

  @override
  String todayWorkoutSetsCompleted(Object done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$done/$_temp0セット完了';
  }

  @override
  String todayWorkoutSetLabel(Object number) {
    return 'セット$number';
  }

  @override
  String todayWorkoutRepsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0回';
  }

  @override
  String get todayStretchTitle => 'ストレッチと可動域';

  @override
  String get todayLifestyleTitle => 'ライフスタイル日記';

  @override
  String get todayLifestyleCaffeine => 'カフェイン';

  @override
  String get todayLifestyleCaffeineSub => '今日の杯数';

  @override
  String get todayLifestyleAlcohol => 'アルコール';

  @override
  String get todayLifestyleAlcoholSub => '今日の単位数';

  @override
  String get todayLifestyleScreenTime => 'スクリーンタイム';

  @override
  String get todayLifestyleOutdoorTime => '屋外で過ごした時間';

  @override
  String get todayLifestyleSocial => '人との交流';

  @override
  String get todayLifestyleSocialSub => '心の通うつながり';

  @override
  String get todayLifestyleStressLevel => 'ストレス度';

  @override
  String get todayLifestyleStressCalm => '穏やか';

  @override
  String get todayLifestyleStressMax => '最大';

  @override
  String get todayLifestyleNotes => 'メモ';

  @override
  String get todayLifestyleNotesHint => '今日の気づき…';

  @override
  String get todayLifestyleSave => '日記を保存';

  @override
  String get todayLifestyleSavedSnack => 'ライフスタイル日記を保存しました';

  @override
  String authResetLinkSent(Object email) {
    return '$email を使うアカウントがある場合は、再設定リンクがまもなく届きます。';
  }

  @override
  String categoriesValueWithUnit(Object unit) {
    return '値（$unit）';
  }

  @override
  String educationTrackerTitle(Object title) {
    return '学習 · $title';
  }

  @override
  String financeBudgetOverLimit(Object percent) {
    return '$percent% · 上限を超えています';
  }

  @override
  String lifeDashboardGoalsStreak(num habitCount, Object streak) {
    String _temp0 = intl.Intl.pluralLogic(
      habitCount,
      locale: localeName,
      other: '習慣$habitCount件を実施中 · 記録$streak日連続',
      one: '習慣1件を実施中 · 記録$streak日連続',
    );
    return '$_temp0';
  }

  @override
  String lifeHabitsTodayCompleted(Object completed, Object total) {
    return '今日$completed/$total件完了';
  }

  @override
  String lifeQpWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      one: '$weeks',
    );
    return '残り$_temp0週間';
  }

  @override
  String lifeQpPriority(Object priority) {
    return '優先度$priority';
  }

  @override
  String lifeQpDeleteGoalConfirm(Object title) {
    return '目標「$title」を削除してもよろしいですか？';
  }

  @override
  String lifeBreathingRhythmCycle(Object rhythm, Object cycle, Object total) {
    return '$rhythm · $cycle/$totalサイクル';
  }

  @override
  String lifeBreathingCyclesHeartbeat(Object cycle, Object total) {
    return '$cycle/$totalサイクル';
  }

  @override
  String lifeFreedomAgeQuote(Object age) {
    return '「現在のペース、つまり四半期ごとの積立と貯蓄率38%を続けると、$age歳で経済的自由を達成する見込みです。」';
  }

  @override
  String lifeFreedomYearsSwr(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years',
      one: '$years',
    );
    return '$_temp0年後 · 安全な取り崩し率4%';
  }

  @override
  String lifeMeditationProgramStarted(Object title) {
    return '$titleプログラムを開始しました';
  }

  @override
  String lifeProjectTitle(Object title) {
    return '暮らし · $title';
  }

  @override
  String lifeVisionReadQuote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '「2025年12月に書いてから、過去4か月で3回読み返しました。$_temp0段落はまだ変更されていません。」';
  }

  @override
  String lifeCenterTodayEntries(Object count) {
    return '今日の記録（$count件）';
  }

  @override
  String logEditValueUnitRecords(Object value, Object unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$value $unit • 記録$_temp0件';
  }

  @override
  String logEditRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '記録$_temp0件';
  }

  @override
  String logEditValueLabel(Object value, Object unit) {
    return '値：$value $unit';
  }

  @override
  String onboardingItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0項目';
  }

  @override
  String programsDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0日間';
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
    return '「$programName」の取り組みが完了しました。$_temp0日中$completed日を完了（継続率$consistency%）しました$missedSuffix。';
  }

  @override
  String programsGraduationMissedSuffix(int missedDays) {
    String _temp0 = intl.Intl.pluralLogic(
      missedDays,
      locale: localeName,
      other: '$missedDays',
      one: '$missedDays',
    );
    return ' · お休みは$_temp0日でした';
  }

  @override
  String programsWeeklyLetterHigh(Object week, Object days, Object program) {
    return '$week週目が終わり、ほぼ毎日取り組めました（$days/7日）。「$program」のリズムが身についてきています。今週難なくできたことも、以前は大変だったことを忘れないでください。先週は遠く感じたことが、今では習慣になりつつあります。素晴らしいペースです。';
  }

  @override
  String programsWeeklyLetterMid(Object week, Object days) {
    return '$week週目は7日中$days日、一歩を踏み出しました。心身が慣れつつあり、半分を超えて続けられているのは無理なく続けやすいペースです。取り組めた日には、何が共通していたでしょうか。来週もその環境を大切にしてみましょう。';
  }

  @override
  String programsWeeklyLetterLow(Object week, Object days) {
    return '$week週目は7日中$days日。少ない数字ではありません。ゼロより前に進んでいます。休んだ日を責めないでください。怠けているのではなく、きっかけが足りないか、難しすぎるのかもしれません。10分を3分にするなど、一歩を小さくして、来週から試しましょう。';
  }

  @override
  String programsWeeklyLetterZero(Object week) {
    return '$week週目が終わりました。まだ定着していなくても大丈夫です。多くの人は最初、つまずき、立ち上がり、また試します。プログラムを待たせていると思う必要はありません。いつでも1日目から始められます。今週足りなかったものを整えて、また戻ってきましょう。';
  }

  @override
  String routinesEveryDayAt(Object time) {
    return '毎日$time';
  }

  @override
  String routinesInsightTopRoutine(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$name · 過去30日間で$_temp0回';
  }

  @override
  String routinesHealthSyncCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ ヘルスデータから$_temp0件のルーティンを完了にしました。';
  }

  @override
  String routinesCompletedToday(Object name) {
    return '✓ 今日の「$name」を完了しました';
  }

  @override
  String routinesCountRegistered(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return 'ルーティン$_temp0件を保存済み';
  }

  @override
  String routinesCountFromTemplate(Object base) {
    return '$base · テンプレートまたは自分で作成';
  }

  @override
  String routinesCountShown(Object base, Object shown) {
    return '$base · $shown件表示';
  }

  @override
  String routinesDeleteConfirm(Object name) {
    return '「$name」を削除します。この操作は取り消せません。';
  }

  @override
  String routinesReminderAt(Object time) {
    return 'リマインダー$time';
  }

  @override
  String routinesUpdatedSnack(Object name) {
    return '✓「$name」を更新しました';
  }

  @override
  String routinesCreatedSnack(Object name) {
    return '✓ ルーティン「$name」を作成しました';
  }

  @override
  String routinesEndDate(Object day, Object month, Object year) {
    return '終了：$year年$month月$day日';
  }

  @override
  String routinesValueCheckInTarget(Object target) {
    return '目標：$target · 今日はどのくらい取り組みましたか？';
  }

  @override
  String templatesExpertDesignsTagline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '専門家による$_temp0種類の設計 · 選択 → 調整 → 利用';
  }

  @override
  String templatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'テンプレート$_temp0件';
  }

  @override
  String templatesStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0ステップ';
  }

  @override
  String templatesDomainTitle(Object domain) {
    return '$domain · テンプレート';
  }

  @override
  String templatesItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0項目';
  }

  @override
  String templatesCustomizeSoon(Object title) {
    return '「$title」のカスタマイズは近日対応予定です';
  }

  @override
  String templatesNoResults(Object query) {
    return '「$query」に一致する結果はありません';
  }

  @override
  String get authErrorEmailPasswordRequired => '「メールアドレスとパスワードが必要です。」';

  @override
  String get authErrorPasswordPolicy => '「パスワードがセキュリティ要件を満たしていません。」';

  @override
  String get authConfirmEmailNotice => '「メールを確認し、アカウントを認証してください。」';

  @override
  String get authErrorCredentialsMismatch =>
      '「メールアドレスまたはパスワードが一致しません。もう一度試しますか？」';

  @override
  String get authForgotPasswordTitle => 'パスワードをリセット';

  @override
  String get authForgotPasswordBody => 'メールアドレスにリセット用リンクを送信します。';

  @override
  String get authEmailHint => 'メールアドレス';

  @override
  String get authCancel => 'キャンセル';

  @override
  String get authSend => '送信';

  @override
  String get authErrorValidEmailRequired => '「有効なメールアドレスが必要です。」';

  @override
  String get authWelcomeTitle => 'LifeOSへ\nようこそ。';

  @override
  String get authWelcomeSubtitle => '「あなたのデータは、あなたのものです。」';

  @override
  String get authEmailLabel => 'メールアドレス';

  @override
  String get authEmailSampleHint => 'name@example.com';

  @override
  String get authPasswordLabel => 'パスワード';

  @override
  String get authForgotPasswordLink => 'パスワードを忘れた場合';

  @override
  String get authPasswordMinHint => '8文字以上';

  @override
  String get authPasswordRuleMinLength => '8文字以上';

  @override
  String get authPasswordRuleUppercase => '大文字を1文字以上';

  @override
  String get authPasswordRuleLowercase => '小文字を1文字以上';

  @override
  String get authPasswordRuleDigit => '数字を1文字以上';

  @override
  String get authPasswordRuleSpecial => '記号を1文字以上（!@#\$%^&*...）';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'このメールアドレスのアカウントがすでにある可能性があります。ログインするか、パスワードをリセットしてください。';

  @override
  String get authErrorLabel => 'エラー';

  @override
  String get authCreateAccount => 'アカウントを作成';

  @override
  String get authSignIn => 'ログイン';

  @override
  String get authLegalPrefix => '続行することで、';

  @override
  String get authTermsOfUse => '利用規約';

  @override
  String get authLegalAnd => 'と';

  @override
  String get authPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get authLegalSuffix => 'に同意したものとみなされます。';

  @override
  String get authSignInTab => 'ログイン';

  @override
  String get authSignUpTab => '新規登録';

  @override
  String get routinesDeleteConfirmTitle => 'ルーティンを削除しますか？';

  @override
  String get routinesDeleteCancel => 'キャンセル';

  @override
  String get routinesDeleteConfirmButton => '削除';

  @override
  String routinesCompletedSnack(Object name) {
    return '✓ 今日の「$name」を完了しました';
  }

  @override
  String routinesDeletedSnack(Object name) {
    return '「$name」を削除しました';
  }

  @override
  String routinesTodayCompletedSnack(Object name) {
    return '✓「$name」を完了しました';
  }

  @override
  String get routineReminderChannelName => 'ルーティンのリマインダー';

  @override
  String get routineReminderChannelDesc => '毎日のルーティンをお知らせします';

  @override
  String get routineReminderTitle => 'ルーティンの時間です';

  @override
  String get routineReminderBodyCalm =>
      'そっとお知らせします。ルーティンは、準備ができたときにいつでも取り組めます。';

  @override
  String get routineReminderBodyTough => '言い訳はなし。今日のルーティンを、今すぐやり切りましょう。';

  @override
  String get routineReminderBodyStoic => '自分で決められること、それがこのルーティンです。大切に取り組みましょう。';

  @override
  String get routineReminderActionDone => '完了';

  @override
  String get logEditTopBarLabel => '記録 · 編集';

  @override
  String get logEditTitle => '一日のチェックイン';

  @override
  String get logEditSearchHint => 'カテゴリを検索';

  @override
  String get logEditNoValueYet => '値がまだありません';

  @override
  String get logEditNoRecordsYet => '記録がまだありません';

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
  String get healthBodyLastMeasurementMeta => '最新の測定 · 今朝07:14';

  @override
  String get healthVitalsLastUpdatedMeta => '最終更新 · 04:18 · APPLE WATCH';

  @override
  String get healthBloodworkValueLabel => '測定値';

  @override
  String get healthBloodworkSaveButton => '保存';

  @override
  String get financeBudgetMonthHeader => '今月 · 4月';

  @override
  String get financeSubsRoleTagFinance => '家計';

  @override
  String get financeSubsSectionActive => '利用中 · 5件';

  @override
  String get financeSubsSectionUnused => '未使用 · 2件';

  @override
  String get onboardingFlowLifeAppBarTitle => '暮らしの設定';

  @override
  String get onboardingFlowSkip => 'スキップ';

  @override
  String get onboardingFlowNext => '次へ';

  @override
  String get onboardingFlowBuilding => '作成中…';

  @override
  String get onboardingFlowLifeIdentityTitle => 'どんな自分になりたいですか？';

  @override
  String get onboardingFlowLifeIdentitySubtitle => '目指している人物像を描いてみましょう。';

  @override
  String get onboardingFlowLifeIdentityHint =>
      '例：自分の意思で生きる、自律的で経済的に自立したクリエイター。';

  @override
  String get onboardingFlowLifeIdentityTagsLabel => 'なりたい自分のタグ';

  @override
  String get onboardingFlowLifeDomainTitle => '暮らしの優先順位';

  @override
  String get onboardingFlowLifeDomainSubtitle =>
      '各分野が自分の人生でどのくらい大切か、1〜5で評価してください。';

  @override
  String get onboardingFlowLifeDomainHealth => '健康';

  @override
  String get onboardingFlowLifeDomainFinance => '家計';

  @override
  String get onboardingFlowLifeDomainEducation => '学習';

  @override
  String get onboardingFlowLifeDomainRelationships => '人間関係';

  @override
  String get onboardingFlowLifeDomainMindset => '考え方';

  @override
  String get onboardingFlowLifeDomainFreedom => '自由';

  @override
  String get onboardingFlowLifeVisionTitle => '長期的なビジョン';

  @override
  String get onboardingFlowLifeVisionSubtitle => 'さまざまな期間の目標を追加しましょう。';

  @override
  String get onboardingFlowLifeAddGoal => '目標を追加';

  @override
  String get onboardingFlowLifeGoalHorizonLabel => '期間';

  @override
  String get onboardingFlowLifeGoalTitleLabel => 'タイトル';

  @override
  String get onboardingFlowLifeGoalTargetLabel => '測定可能な目標値';

  @override
  String get onboardingFlowLifeGoalTargetHint => '例：純資産10万ドル';

  @override
  String get onboardingFlowCancel => 'キャンセル';

  @override
  String get onboardingFlowAdd => '追加';

  @override
  String get onboardingFlowLifeDirectionTitle => '進む方向';

  @override
  String get onboardingFlowLifeDirectionSubtitle => '今年、何を基準に判断していますか？';

  @override
  String get onboardingFlowLifePrimaryFocusLabel => '今年最も力を注ぐこと';

  @override
  String get onboardingFlowLifePrimaryFocusHint => '例：自分の事業を通じて経済的に自立する';

  @override
  String get onboardingFlowLifeChangeLabel => '変える必要があること';

  @override
  String get onboardingFlowLifeChangeHint => '例：集中して取り組む時間を先延ばしにしない';

  @override
  String get onboardingFlowLifeAlignmentTitle => '目標に沿った一日の基準';

  @override
  String get onboardingFlowLifeAlignmentSubtitle => 'どんな一日を、目標に沿って過ごせた日としますか？';

  @override
  String get onboardingFlowLifeAlignmentMinTask => '重要なタスクを少なくとも1件完了する';

  @override
  String get onboardingFlowLifeAlignmentProductiveHours => '生産的な時間を3時間以上記録する';

  @override
  String get onboardingFlowLifeAlignmentFollowRoutine => '毎日のルーティンに取り組む';

  @override
  String get onboardingFlowLifeAlignmentCustom => '自分で基準を設定';

  @override
  String get onboardingFlowLifeFinishButton => '暮らしの設定を終了';

  @override
  String get onboardingFlowEducationAppBarTitle => '学習の設定';

  @override
  String get onboardingFlowEducationFocusTitle => '現在力を入れていること';

  @override
  String get onboardingFlowEducationFocusSubtitle =>
      '今、学習やキャリアで最も重視している目標は何ですか？';

  @override
  String get onboardingFlowEducationFocusUniversity => '大学';

  @override
  String get onboardingFlowEducationFocusExam => '試験';

  @override
  String get onboardingFlowEducationFocusCareerSwitch => 'キャリアチェンジ';

  @override
  String get onboardingFlowEducationFocusSkillBuilding => 'スキル習得';

  @override
  String get onboardingFlowEducationInterestTagsLabel => '関心のタグ';

  @override
  String get onboardingFlowEducationWeeklyTarget => '週間目標';

  @override
  String get onboardingFlowEducationItemsTitle => '学習テーマ';

  @override
  String get onboardingFlowEducationItemsSubtitle =>
      '現在取り組んでいる講座、本、プロジェクトを追加しましょう。';

  @override
  String get onboardingFlowEducationAddItem => 'テーマを追加';

  @override
  String get onboardingFlowEducationAddItemHint => '例：微積分入門、Python集中講座';

  @override
  String get onboardingFlowEducationAvailabilityTitle => '一週間の空き時間';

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
  String get onboardingFlowEducationScheduleTitle => 'スケジュールの作成';

  @override
  String get onboardingFlowEducationScheduleSubtitle =>
      '一週間の学習時間を均等に分けました。必要に応じて調整してください。';

  @override
  String get onboardingFlowEducationScheduleEmpty => 'スケジュールはまだ作成されていません。';

  @override
  String get onboardingFlowEducationReviewTitle => '確認して作成';

  @override
  String get onboardingFlowEducationReviewSubtitle => '学習環境の準備ができました。';

  @override
  String get onboardingFlowEducationReviewFocusLabel => '重点項目';

  @override
  String get onboardingFlowEducationReviewActiveItems => '取り組み中のテーマ';

  @override
  String get onboardingFlowEducationFinishButton => '設定を終了';

  @override
  String get onboardingFlowFinanceAssetValueLabel => '現在の価値（\$）';

  @override
  String get templatesLibraryTitle => 'テンプレートライブラリ';

  @override
  String templatesLibraryDomainHeader(Object domain) {
    return 'テンプレート · $domain';
  }

  @override
  String get templatesScratchRoutine => '最初からルーティンを作成';

  @override
  String get templatesReadyHeading => '既成テンプレート';

  @override
  String get templatesRecommendCta => '何から始めるか迷っていますか？ 科学的根拠に基づく始め方を提案します。';

  @override
  String get templatesSearchHint => 'テンプレートを検索…';

  @override
  String get templatesDomainAll => 'すべて';

  @override
  String get templatesNoMatch => '一致するテンプレートはありません';

  @override
  String get templatesNotFoundTitle => 'テンプレートが見つかりません';

  @override
  String get templatesNotFoundHeading => 'このテンプレートは存在しません';

  @override
  String templatesIdLabel(Object id) {
    return 'ID：$id';
  }

  @override
  String get templatesSectionDescription => '説明';

  @override
  String get templatesSectionWhy => 'この方法を選ぶ理由';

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
  String templatesAddedToList(Object title) {
    return '✓「$title」をルーティン一覧に追加しました';
  }

  @override
  String get templatesPlayerTitle => 'ステップごとに';

  @override
  String get templatesNoSteps => 'このテンプレートにはステップがありません';

  @override
  String templatesPlayerProgress(Object title, Object current, Object total) {
    return '$title · $current/$total';
  }

  @override
  String templatesStepNumber(Object number) {
    return 'ステップ$number';
  }

  @override
  String get templatesBack => '戻る';

  @override
  String get templatesFinishAddRoutine => '終了してルーティンに追加';

  @override
  String get templatesNextStep => '次のステップ';

  @override
  String get templatesUniversalTitle => 'ライブラリ';

  @override
  String get templatesUniversalSearchHint => 'テンプレート、検査、手順を検索…';

  @override
  String get templatesUniversalEmptyCategory => 'このカテゴリにはコンテンツがありません';

  @override
  String get categoriesTitle => 'カテゴリ';

  @override
  String get categoriesArchive => 'アーカイブ';

  @override
  String get categoriesEmptyTitle => 'カテゴリがまだありません';

  @override
  String get categoriesEmptyMessage => '最初のカテゴリを追加して始めましょう。';

  @override
  String get categoriesSearchHint => 'カテゴリを検索';

  @override
  String get categoriesNoMatchTitle => '一致なし';

  @override
  String get categoriesNoMatchMessage => '別の言葉で検索してください。';

  @override
  String get categoriesInactive => '無効';

  @override
  String get categoriesBuiltIn => '標準搭載';

  @override
  String get categoriesUnarchived => 'カテゴリのアーカイブを解除しました';

  @override
  String get categoriesArchived => 'カテゴリをアーカイブしました';

  @override
  String get categoriesActionFailed => '操作に失敗しました';

  @override
  String get categoriesLoadFailedTitle => 'カテゴリを読み込めませんでした';

  @override
  String get categoriesTryAgain => 'もう一度お試しください。';

  @override
  String get categoriesNewCategory => '新しいカテゴリ';

  @override
  String get categoriesFieldTitle => 'タイトル';

  @override
  String get categoriesFieldType => '種類';

  @override
  String get categoriesTypeBoolean => 'はい/いいえ（完了／未完了）';

  @override
  String get categoriesTypeNumeric => '数値（kg、分、₺、回数）';

  @override
  String get categoriesTypeText => 'テキスト';

  @override
  String get categoriesTypeScale => '尺度（1〜10、0〜5）';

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
  String get categoriesNameRequired => '名前を入力してください';

  @override
  String get categoriesNameTaken => 'この名前はすでに使われています';

  @override
  String get categoriesCreated => 'カテゴリを作成しました';

  @override
  String get categoriesCreateFailed => 'カテゴリを作成できませんでした';

  @override
  String get categoriesTypeShortBoolean => 'はい/いいえ';

  @override
  String get categoriesTypeShortScale => '尺度';

  @override
  String get categoriesTypeShortNumeric => '数値';

  @override
  String get categoriesDetailFallback => 'カテゴリ';

  @override
  String get categoriesNotFound => 'カテゴリが見つかりません';

  @override
  String categoriesDetailHeader(Object title) {
    return 'カテゴリ · $title';
  }

  @override
  String get categoriesSectionDetails => '詳細';

  @override
  String get categoriesActive => '有効';

  @override
  String get categoriesSave => '保存';

  @override
  String get categoriesSectionLogs => '記録';

  @override
  String get categoriesNoEntries => '記録がまだありません。';

  @override
  String get categoriesSectionPlans => '計画';

  @override
  String get categoriesAddPlan => '計画を追加';

  @override
  String get categoriesNoPlans => '計画がまだありません。';

  @override
  String get categoriesYes => 'はい';

  @override
  String get categoriesNo => 'いいえ';

  @override
  String categoriesSourceLabel(Object source) {
    return '出典：$source';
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
  String get categoriesSummaryCount => '記録件数';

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
  String get categoriesDeleteConfirmTitle => 'カテゴリを削除しますか？';

  @override
  String get categoriesDeleteConfirmBody => 'このカテゴリ内のすべての記録が削除されます。';

  @override
  String get categoriesDelete => '削除';

  @override
  String get categoriesNewPlan => '新しい計画';

  @override
  String get categoriesEditPlan => '計画を編集';

  @override
  String get categoriesFieldCadence => '頻度';

  @override
  String get categoriesFieldDetailOptional => '詳細（任意）';

  @override
  String get categoriesDeletePlanTitle => '計画を削除しますか？';

  @override
  String get categoriesDeletePlanBody => 'この計画を完全に削除します。';

  @override
  String onboardingStepOf(Object step, Object total) {
    return 'ステップ$step／$total';
  }

  @override
  String get onboardingBack => '戻る';

  @override
  String get onboardingContinue => '続ける';

  @override
  String get onboardingInitialize => 'LifeOSを初期設定';

  @override
  String get onboardingOptionalSuffix => '（任意）';

  @override
  String get onboardingStepActorTitle => 'あなた自身';

  @override
  String get onboardingStepActorSubtitle => '身体情報は、LifeOSが算出するすべての指標の基準になります。';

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
  String get onboardingStepEngineTitle => '身体の状態';

  @override
  String get onboardingStepEngineSubtitle =>
      '現在の持病、薬、サプリメントは、安全性に配慮し、状況に合うAIの助言をするために使われます。';

  @override
  String get onboardingConditionsLabel => '持病・症状';

  @override
  String get onboardingConditionsHint => '例：喘息、高血圧';

  @override
  String get onboardingMedicationsLabel => '服用中の薬';

  @override
  String get onboardingMedicationNamePlaceholder => '薬の名前';

  @override
  String get onboardingMedicationDosePlaceholder => '服用量（例：10mg）';

  @override
  String get onboardingMedicationFreqPlaceholder => '頻度（例：1日1回）';

  @override
  String get onboardingSupplementsLabel => 'サプリメント';

  @override
  String get onboardingSupplementNamePlaceholder => 'サプリメント名';

  @override
  String get onboardingSupplementFreqPlaceholder => '頻度（例：毎日）';

  @override
  String get onboardingAllergiesLabel => 'アレルギー';

  @override
  String get onboardingAllergiesHint => '例：ピーナッツ、ペニシリン';

  @override
  String get onboardingStepMotionTitle => '活動';

  @override
  String get onboardingStepMotionSubtitle => '普段の活動量と、定期的にトレーニングできる曜日を設定しましょう。';

  @override
  String get onboardingActivityLevelLabel => '活動量';

  @override
  String get onboardingActivitySedentary => '座りがち';

  @override
  String get onboardingActivitySedentaryDesc => 'デスクワークが中心で、座っていることが多い。';

  @override
  String get onboardingActivityLight => '軽い運動をする';

  @override
  String get onboardingActivityLightDesc => '週1〜3回の軽い運動。';

  @override
  String get onboardingActivityModerate => '適度に運動する';

  @override
  String get onboardingActivityModerateDesc => '週3〜5回の中程度の運動。';

  @override
  String get onboardingActivityVery => '非常に活発';

  @override
  String get onboardingActivityVeryDesc => '週6回以上の激しい運動。';

  @override
  String get onboardingActivitySuper => '極めて活発';

  @override
  String get onboardingActivitySuperDesc => 'アスリート、または身体を使う仕事。';

  @override
  String get onboardingWorkoutDaysLabel => 'トレーニングする曜日';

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
  String get onboardingStepRechargeTitle => '休息';

  @override
  String get onboardingStepRechargeSubtitle => '質のよい睡眠が、ほかのすべての指標の土台になります。';

  @override
  String get onboardingSleepTargetLabel => '目標睡眠時間';

  @override
  String get onboardingUnitHours => '時間';

  @override
  String get onboardingScheduleLabel => 'スケジュール';

  @override
  String get onboardingBedtimeLabel => '就床時刻';

  @override
  String get onboardingWakeUpLabel => '起床';

  @override
  String get onboardingStepNorthStarTitle => '目指す指針';

  @override
  String get onboardingStepNorthStarSubtitle => '進む方向を選んでください。残りはこちらで計算します。';

  @override
  String get onboardingGoalLose => '減量';

  @override
  String get onboardingGoalLoseDesc => '除脂肪量を保ちながら、継続的なカロリー不足を目指します。';

  @override
  String get onboardingGoalMaintain => '現状維持';

  @override
  String get onboardingGoalMaintainDesc => '体重を安定させ、パフォーマンスと回復を重視します。';

  @override
  String get onboardingGoalGain => '増量';

  @override
  String get onboardingGoalGainDesc => '筋肥大を目指してカロリー摂取を増やします。';

  @override
  String get onboardingDailyFuelLabel => '一日のエネルギー';

  @override
  String onboardingDailyCalories(Object calories) {
    return '${calories}kcal';
  }

  @override
  String get onboardingBmrLabel => 'BMR';

  @override
  String get onboardingTdeeLabel => 'TDEE';

  @override
  String get onboardingProteinLabel => 'たんぱく質';

  @override
  String onboardingProteinGrams(Object grams) {
    return '${grams}g';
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
  String get authErrorOffline => 'オフラインです。接続を確認し、再試行してください。';

  @override
  String get authErrorRateLimited =>
      '短時間に試行が多すぎます。アカウントを守るため、新しい試行を数分間止めています。アドレスとパスワードを確認してから、もう一度お試しください。依頼したメールは届くまで最大1時間かかることがあります。';

  @override
  String get authErrorRateLimitedMail =>
      '短時間にメールの依頼が多すぎます。アカウントを守るため、新しい依頼をしばらく止めています。受信トレイと迷惑メールフォルダを確認してください。新しいメールは少し後、遅くとも1時間後には依頼できます。';

  @override
  String get authErrorEmailUnconfirmed => 'ログインする前にメールアドレスを確認してください。';

  @override
  String get authErrorRecoveryExpired =>
      'このリセット用リンクは期限切れか、すでに使われています。新しいリンクをリクエストしてください。';

  @override
  String get authErrorSessionExpired => 'セッションの有効期限が切れました。もう一度ログインしてください。';

  @override
  String get authErrorSessionEnded =>
      'ログアウトされました。記録はこのスマートフォンに残っています。同じアカウントでログインすると表示されます。';

  @override
  String get authErrorSessionChanged =>
      'セッションが変わりました。続けるには、新しいリセット用リンクを開いてください。';

  @override
  String get authErrorUnavailable => 'リクエストを完了できませんでした。もう一度お試しください。';

  @override
  String get authErrorCaptchaFailed => 'セキュリティ確認に失敗しました。もう一度お試しください。';

  @override
  String get authCaptchaLabel => 'セキュリティ確認';

  @override
  String get authCheckEmailTitle => 'メールを確認してください';

  @override
  String authCheckEmailBody(Object email) {
    return '$email が新しいアカウントに使える場合は、確認リンクが届きます。リンクを開いてアカウントの設定を完了してください。このアドレスのアカウントをすでにお持ちですか？ログインするか、パスワードを再設定してください。';
  }

  @override
  String get authCheckEmailResend => 'メールを再送する';

  @override
  String authCheckEmailResendIn(int seconds) {
    return '$seconds秒後に再送できます';
  }

  @override
  String get authCheckEmailResent => 'このアドレスでリンクを受け取れる場合は、まもなく届きます。';

  @override
  String authCheckEmailUnconfirmedBody(Object email) {
    return 'まず $email を確認してください。お送りしたメールのリンクを開きます。届いていないか期限が切れている場合は、下から新しいリンクを依頼してください。';
  }

  @override
  String get authCheckEmailChange => '別のアドレスを使う';

  @override
  String get authLinkWorking => 'リンクを開いています…';

  @override
  String get authLinkSwitchTitle => 'アカウントを切り替えますか？';

  @override
  String authLinkSwitchBody(Object email) {
    return '$email でログイン中です。このリンクは送信先のアカウントを開き、この端末の現在のログインを終了します。ご自身でこのメールをリクエストした場合のみ開いてください。';
  }

  @override
  String get authLinkSwitchConfirm => 'リンクを開く';

  @override
  String get authLinkConfirmedTitle => 'メールアドレスを確認しました';

  @override
  String authLinkConfirmedBody(Object email) {
    return '$email でログインしました。';
  }

  @override
  String get authLinkFailedTitle => 'このリンクは使えませんでした';

  @override
  String get authLinkExpired =>
      '期限切れか、すでに使われています。メールアドレスが確認済みなら、そのままログインしてください。まだの場合は、新しいメールを送信してください。';

  @override
  String get authLinkDamaged =>
      'リンクが不完全か、壊れているか、LifeOS のものではありません。LifeOS からのメールで直接開くか、新しいメールを送信してください。';

  @override
  String get authLinkSendConfirmation => '確認メールを再送信';

  @override
  String get authLinkSendReset => 'リセット用メールを再送信';

  @override
  String authLinkSent(Object email) {
    return '$email に手続き待ちのアカウントがある場合、新しいメールが届きます。';
  }

  @override
  String get authErrorNotInThisVersion =>
      'このバージョンではアカウントへのログインは利用できません。データはこの端末に保存されたままです。';

  @override
  String get onb2HeroTitle => '暮らし全体を見渡すAI。';

  @override
  String get onb2HeroTitleNoAi => '暮らしのすべてを、ひとつの場所に。';

  @override
  String get onb2HeroQuote => '端末に記録。手動入力はオフラインでも使えます。';

  @override
  String get onb2Proof1T => '端末内の記録';

  @override
  String get onb2Proof1D => '毎日の記録を端末に保存。クラウド同期は任意です。';

  @override
  String get onb2Proof2T => 'アカウント不要';

  @override
  String get onb2Proof2D => 'メールアドレス不要。使い始めからすべて利用できます。';

  @override
  String get onb2Proof3T => '承認して使うAI';

  @override
  String get onb2Proof3D => 'オンラインAIが利用可能な場合、送信前にテキストの内容と提供元を確認してください。';

  @override
  String get onb2Disclaimer =>
      'LifeOSは医療アプリではなく、診断や治療を行いません。表示されるパターンは相関であり、因果関係ではありません。';

  @override
  String get onb2DisclaimerAck => 'わかりました';

  @override
  String get onb2Start => '始める';

  @override
  String get onboardingPhoneEnough =>
      'スマートウォッチは必要ありません。LifeOSは、スマートフォンのデータと手動の記録だけですべて利用できます。';

  @override
  String get onboardingAhaExampleTag => '分析の例';

  @override
  String get onboardingAhaExampleInsight => '睡眠が6時間を下回る週には、支出が23%増えています。';

  @override
  String get onboardingAhaExampleSubtitle =>
      'LifeOSは、あなたが選んで記録したデータの関連を探します。これは説明用の例で、予測ではありません。パターンを見つけるには十分な共通データが必要で、見つかるとは限りません。';

  @override
  String get onb2IntentTitle => '今、最も改善したいことは何ですか？';

  @override
  String get onb2IntentSub => '一つ選ぶと、あなたの分身がそこから始めます。後からいつでも変更できます。';

  @override
  String get onb2IntentSleep => '睡眠の改善';

  @override
  String get onb2IntentSleepD => 'リズムと休息';

  @override
  String get onb2IntentEnergy => 'もっと元気に';

  @override
  String get onb2IntentEnergyD => '運動と栄養';

  @override
  String get onb2IntentMoney => 'お金の管理';

  @override
  String get onb2IntentMoneyD => '予算と貯蓄';

  @override
  String get onb2IntentFocus => '集中と学習';

  @override
  String get onb2IntentFocusD => '深い集中作業';

  @override
  String get onb2IntentHabit => '習慣の継続';

  @override
  String get onb2IntentHabitD => 'ルーティンと継続記録';

  @override
  String get onb2IntentBalance => '全体のバランス';

  @override
  String get onb2IntentBalanceD => 'いろいろなことを少しずつ';

  @override
  String get onb2SkipForNow => '今はスキップ';

  @override
  String get onb2Continue => '続ける';

  @override
  String get onb2ContextTitle => '簡単な質問をいくつか。';

  @override
  String get onb2ContextSub => '薬や身体情報などの詳しい項目は、初めてその機能を使うときに設定します。';

  @override
  String get onb2BedtimeQ => '普段は何時ごろ寝ますか？';

  @override
  String get onb2BedBefore22 => '22:00より前';

  @override
  String get onb2BedAfter01 => '01:00より後';

  @override
  String get onb2WakeQ => '目標の起床時刻は？';

  @override
  String get onb2WakeVariable => '日によって違う';

  @override
  String get onb2SleepTargetLabel => '目標睡眠時間';

  @override
  String get onb2SkipStep => 'スキップ';

  @override
  String get onb2TwinForming => 'あなたの分身を作成しています。';

  @override
  String get onb2TwinFormingSub => '選んだ内容をもとに、実際に始められる形に整えています。';

  @override
  String get onb2SeedRoutineSub => '3ステップ · 毎日';

  @override
  String get onb2SeedTrackingT => '記録する準備ができました';

  @override
  String get onb2SeedTrackingD => 'クイック追加と手動の記録';

  @override
  String get onb2SeedInsightT => '最初の分析目標';

  @override
  String get onb2SeedInsightD => '14日分のデータで最初のパターンを探す';

  @override
  String get onb2Ready => '準備完了';

  @override
  String get onb2RoutineSleep => '夜のリラックス';

  @override
  String get onb2RoutineEnergy => '朝の活力ルーティン';

  @override
  String get onb2RoutineMoney => '夜の支出記録';

  @override
  String get onb2RoutineFocus => '深く集中する時間';

  @override
  String get onb2RoutineHabit => '毎日のきっかけルーティン';

  @override
  String get onb2RoutineBalance => '夜のバランスルーティン';

  @override
  String get onb2FirstTouchTitle => '今日はワンタップから。';

  @override
  String get onb2FirstTouchSub => '飲んだ水を記録しましょう。ここから、あなたの分身が学び始めます。';

  @override
  String get onb2WaterCup => 'コップ一杯の水';

  @override
  String get onb2WaterHint => '飲むたびに追加 · 目標2.5L';

  @override
  String get onb2FirstLogCelebrate => '「続ける」をタップすると、選んだ量が保存されます。';

  @override
  String get onb2WaterRecorded => 'この量はすでに記録されています。続行しても重複して追加されません。';

  @override
  String get onb2DoLater => '後で行う';

  @override
  String get onb2NotifTitle => '夜のルーティンのリマインダーを設定しますか？';

  @override
  String get onb2NotifSub => 'メンターの口調で、一日最大1回。いつでも無効にできます。';

  @override
  String get onb2NotifPreviewApp => 'LifeOS · メンター';

  @override
  String get onb2NotifFootnote => 'しつこい通知はありません。ルーティンの時間にだけ、そっと一度お知らせします。';

  @override
  String get privacyHookPermissionMicro =>
      'リマインダーは端末内で設定され、内容が外部に送られることはありません。';

  @override
  String get onb2NotifDecline => '今はしない';

  @override
  String get onb2NotifAccept => '通知する';

  @override
  String get onb2PaywallTitle => '三つを一つのアプリで？';

  @override
  String get onb2PaywallSub => '健康、お金、学習を一か所に。無料プランから始めて、Premiumも検討できます。';

  @override
  String get onb2FreeFeatures => '5分野 · クイック追加 · 週次まとめ · 実施中のルーティン5件';

  @override
  String get onb2ProFeatures =>
      'ルーティン数の拡大 · 利用可能時の任意オンラインAIとリクエストごとの送信承認 · 分野横断パターン · 月次まとめ';

  @override
  String get onb2ProFeaturesNoAi => 'ルーティン数の拡大 · 分野横断パターン · 月次まとめ';

  @override
  String get onb2ContinueFree => '無料プランで続ける';

  @override
  String get onb2TryPro => 'Premiumを見る';

  @override
  String get todayNowKickerRoutine => '今 · ルーティン';

  @override
  String get todayNowKickerBreak => '今 · ひと呼吸';

  @override
  String get todayNowKickerEvening => '今 · 一日の終わり';

  @override
  String get todayNowMoodSub => '昼のチェックイン · 10秒';

  @override
  String get todayNowEveningTitle => '5分で一日を話しましょう。';

  @override
  String get todayNowEveningSub => 'Z-Report · 音声またはテキスト';

  @override
  String get todayNowStartZ => 'Z-Reportを始める';

  @override
  String get todayNowTomorrow => '明日';

  @override
  String get todayNowComplete => '完了にする';

  @override
  String get todayNowSnooze => '後で';

  @override
  String get todayNowAllDone => '今日の分はすべて完了。各分野の様子を眺めてみましょう。';

  @override
  String get todayNowTodayTag => '今日';

  @override
  String get todaySectionPulse => '分野ごとの状態';

  @override
  String get todayArchiveRow => 'アーカイブ — 過去の日々';

  @override
  String get pw2Hero => '健康、お金、学習を一人の分身に。';

  @override
  String get pw2HeroSub => '無料プランは引き続き使えます。Premiumでは分析や連携機能が加わります。';

  @override
  String get pw2TableTitle => '正直な比較';

  @override
  String get pw2RowDomains => '5分野の基本的な記録';

  @override
  String get pw2RowQuickAdd => 'クイック追加';

  @override
  String get pw2RowWeekly => '週次まとめ';

  @override
  String get pw2RowRoutines => '実施中のルーティン';

  @override
  String get pw2RowTrackers => 'カスタム測定';

  @override
  String get pw2RowAiJournal => '利用可能時の任意のオンラインAI日記分析';

  @override
  String get pw2RowCross => '分野をまたぐ相関';

  @override
  String get pw2RowHealth => 'HealthKit／Health Connect';

  @override
  String get pw2RowMonthly => '月次まとめ';

  @override
  String get pw2RowVoiceZ => '音声Z-Report';

  @override
  String get pw2RowAnalytics => '高度な分析';

  @override
  String get pw2RowExport => 'データの書き出し';

  @override
  String get pw2TrialTitle => '14日間のお試し · いつ何が起きるか';

  @override
  String get pw2TrialNoSurprise => '不意の請求がないよう、日程を明示します。';

  @override
  String get pw2TrialN1T => '今日 · すべて利用可能';

  @override
  String pw2TrialN1D(Object date) {
    return '$date · Proの全機能';
  }

  @override
  String get pw2TrialN2T => '12日目 · まだ無料';

  @override
  String pw2TrialN2D(Object date) {
    return '$date · 残り2日 — ストアでいつでも解約できます';
  }

  @override
  String get pw2TrialN3T => '14日目 · 課金開始';

  @override
  String pw2TrialN3D(Object date) {
    return '$date · 解約しない場合はストアで請求されます';
  }

  @override
  String get pw2TrialCta => '14日間無料で試す';

  @override
  String get pw2OfferConfirmationNote => '確定する前に、ストアで価格、請求条件、利用可能な特典が表示されます。';

  @override
  String get pw2GoPro => 'Premiumにする';

  @override
  String get pw2AlreadyPremium => 'すでにPremiumです';

  @override
  String get pw2CheckingAccount => 'このアカウントの購入を確認しています…';

  @override
  String get pw2CheckFailed =>
      'このアカウントの購入を確認できませんでした。お持ちの権利がまだここに表示されない場合があります。接続を確認して、もう一度お試しください。';

  @override
  String get restoreRefusedOtherAccount =>
      'この購入は別のLifeOSアカウントのものです。利用するには、そのアカウントでログインしてください。';

  @override
  String get restoreRefusedSignIn => 'LifeOSアカウントにログインしてから、もう一度復元してください。';

  @override
  String get restoreRefusedNotConfirmed => 'ストアでこのアカウントの有効な購入を確認できませんでした。';

  @override
  String get restoreRefusedUnreachable =>
      '現在、購入を確認できません。変更は行われていません。後でもう一度お試しください。';

  @override
  String get onb2PlusActive => 'Plusプランは有効です';

  @override
  String get paywallPlusTitle => 'Plusプランをご利用中です。含まれる機能：';

  @override
  String get paywallPlusOther =>
      'その他の機能はPremiumに含まれます。切り替えるには、ストアでPlusを解約してください。期間が終了すると、ここでPremiumを開始できます。';

  @override
  String get paywallManageSubscription => 'サブスクリプションを管理';

  @override
  String get pw2GoPlus => 'Plusにする';

  @override
  String pw2PriceCaption(Object price) {
    return '$price／月 · 自動更新 · いつでも解約可能';
  }

  @override
  String pw2PriceCaptionYearly(Object price) {
    return '$price／年 · 自動更新 · いつでも解約可能';
  }

  @override
  String get pw2PeriodMonthly => '月払い';

  @override
  String get pw2PeriodYearly => '年払い';

  @override
  String pw2YearlySavings(Object percent) {
    return '$percent%お得';
  }

  @override
  String get pw2YearlyTrialNote => '無料お試しは月額プランが対象です。年間プランはすぐに開始されます。';

  @override
  String get pw2NoTrialNote =>
      'この商品にお試し期間はありませんが、無料プランの機能は常にすべて、制限なく使えます。まずは無料プランをお試しください。';

  @override
  String get pw2StoreFailMsg => 'ストアに接続できず、価格を読み込めませんでした。接続を確認してください。';

  @override
  String get pw2CtaWaitsPrice => '価格の読み込み後に利用可能';

  @override
  String get pw2FreeWorks => '価格を読み込めない場合も、無料プランの機能はいつでも、これからもずっとすべて使えます。';

  @override
  String get pw2FreePrice => '₺0';

  @override
  String get privacyHook5 => 'プランを選んでもクラウド同期は有効になりません。任意の連携は設定で個別に管理できます。';

  @override
  String get paywallFreeTierPromise =>
      '無料プランが突然利用できなくなることはありません。現在無料のものは、これからも無料です。';

  @override
  String get twinStateEmpty => '出会ったばかりです。記録が増えるほど、あなたのことがわかってきます。';

  @override
  String get twinStateSparse => '少しずつ形になっています。あと数日、記録を続けてみましょう。';

  @override
  String get twinStateRich => 'あなたのことがよくわかってきました。何か質問はありますか？';

  @override
  String get twinStateDormant => 'ここで待っています。準備ができたら、いつでも戻ってきてください。';

  @override
  String get twinLabel => 'あなたの分身';

  @override
  String get healthConnectTitle => 'ヘルスデータと連携';

  @override
  String healthConnectBody(String source) {
    return '$sourceから、許可した歩数、睡眠、運動のデータを読み取ります。アクセス権は端末のヘルスケア設定で管理できます。';
  }

  @override
  String get healthConnectCta => '連携する';

  @override
  String get healthConnectConnected => '連携済み';

  @override
  String get healthConnectAppleRequestCompleted => 'アクセスのリクエストが完了しました';

  @override
  String get healthConnectAppleReadAccessHint =>
      '読み取り権限はAppleヘルスケアで管理してください。LifeOSでは、どのデータの種類を許可したか確認できません。';

  @override
  String get healthConnectSyncNow => '今すぐ同期';

  @override
  String get healthConnectSyncing => '同期中…';

  @override
  String healthConnectStepsToday(int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps',
      one: '$steps',
    );
    return '今日$_temp0歩';
  }

  @override
  String get healthConnectDenied => '権限が必要です。「設定」でヘルスデータへのアクセスを許可してください。';

  @override
  String get healthPhoneEnough => 'ウェアラブル端末がなくても、スマートフォンだけですべて利用できます。';

  @override
  String get privacyHook2 =>
      '健康、習慣、ルーティンを一か所で記録。ヘルスデータへのアクセスとクラウド同期は任意です。利用できる機能は端末と権限によって異なります。';

  @override
  String get healthSourceApple => 'Appleヘルスケア';

  @override
  String get healthSourceAndroid => 'Health Connect';

  @override
  String get routinesTodayHealthTrackedTooltip => 'ヘルスデータから自動で完了しました';

  @override
  String get healthCoachEmpty => '記録が増えると、ここでコーチが話し始めます。';

  @override
  String get healthReadinessEmptyHint =>
      'Appleヘルスケアと連携するか、記録を追加しましょう。実際のデータをもとに、ここにコンディションスコアや指標が表示されます。';

  @override
  String get healthEmptyToday => '今日の記録はまだありません。追加すると、ここに表示されます。';

  @override
  String get healthEmptyWorkout => '運動の記録はまだありません。';

  @override
  String get healthEmptyNutrition => '食事の記録はまだありません。';

  @override
  String get healthEmptySleep => '睡眠の記録はまだありません。';

  @override
  String get healthEmptyMedication => '薬やサプリメントの記録はまだありません。';

  @override
  String get healthEmptyBloodwork => '血液検査の記録はまだありません。';

  @override
  String healthPillMinutesKcal(Object kcal, Object minutes) {
    return '$minutes分 · ${kcal}kcal';
  }

  @override
  String healthPillMacros(Object c, Object f, Object p) {
    return 'たんぱく質$p · 炭水化物$c · 脂質$f';
  }

  @override
  String healthPillSleepDuration(Object hours, Object minutes) {
    return '睡眠$hours時間$minutes分';
  }

  @override
  String get healthHubWorkoutLogTitle => '運動を記録';

  @override
  String get healthHubWorkoutLogSub => '筋トレや有酸素運動の時間とカロリーを記録';

  @override
  String get healthHubNutritionLogTitle => '食事を記録';

  @override
  String get healthHubNutritionLogSub => '食事のカロリーと三大栄養素を記録。推計は行いません';

  @override
  String get healthEmptyMeasurementHistory => '測定の記録はまだありません。';

  @override
  String get healthEmptyLogCta => '記録を追加';

  @override
  String get chronicTitle => '慢性疾患の記録';

  @override
  String get chronicIntro => '薬、測定、血液検査を定期的に記録する方のために、すべてを一か所にまとめます。';

  @override
  String chronicMedsCount(String count) {
    return '服用中の薬：$count件';
  }

  @override
  String get chronicEmptyMeds => '服用中の薬はまだありません。タップして追加できます。';

  @override
  String chronicMeasurementsLast(String date) {
    return '最後の測定：$date';
  }

  @override
  String get chronicEmptyMeasurements => '測定の記録はまだありません。タップして追加できます。';

  @override
  String chronicBloodworkSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '検査記録$_temp0件 · 最新：$date';
  }

  @override
  String get chronicEmptyBloodwork => '血液検査の記録はまだありません。タップして最初の検査を追加しましょう。';

  @override
  String get healthChronicRowTitle => '慢性疾患の記録';

  @override
  String get healthChronicRowSub => '薬、測定、血液検査を一か所で管理';

  @override
  String get educationMentorEmpty => '学習を記録すると、ここでメンターが話し始めます。';

  @override
  String get educationMentorRoleTag => 'メンター';

  @override
  String get educationHeroEmptyHint => '学習時間を記録すると、週の合計や日別の内訳がここに表示されます。';

  @override
  String get educationEmptyToday => '今日の学習はまだ記録されていません。';

  @override
  String get educationEmptyCourses => 'まだ講座を追加していません。';

  @override
  String get educationEmptyBooks => 'まだ本を追加していません。';

  @override
  String get educationEmptyPomodoro => 'ポモドーロセッションはまだありません。';

  @override
  String get educationEmptyPlan => '週間計画はまだありません。';

  @override
  String get educationEmptyReview => '振り返りには、少なくとも数日分の学習データが必要です。';

  @override
  String get educationEmptyAddCta => 'タスク・テンプレートを追加';

  @override
  String get miscVehicleEmpty => '車両がまだ登録されていません。追加すると、給油、整備、費用を一か所で管理できます。';

  @override
  String get miscVehicleEmptyCta => '車両を追加';

  @override
  String get healthBloodworkEmpty =>
      '血液検査はまだ追加されていません。結果を入力すると、検査項目、基準範囲、推移がここに表示されます。';

  @override
  String get healthVitalsEmptyMessage =>
      'AppleヘルスケアやHealth Connectと連携するか、データを記録すると、ここにバイタルが表示されます。';

  @override
  String get healthBodyMeasurementsEmpty =>
      '身体測定の記録はまだありません。最初の測定を記録すると、体重、ウエスト、体脂肪、筋肉量の推移がここに表示されます。';

  @override
  String get weeklyEssenceEmpty =>
      '一週間のまとめに必要なデータがまだ不足しています。気分、集中、習慣を記録すると、今週の大切なことがここに表示されます。';

  @override
  String get weeklyReflectionEmpty =>
      '振り返りはまだありません。日記が十分にたまると、ここに一週間のまとめが表示されます。';

  @override
  String get mealBreakfast => '朝食';

  @override
  String get mealLunch => '昼食';

  @override
  String get mealDinner => '夕食';

  @override
  String get mealSnack => '間食';

  @override
  String get mealPreWorkout => '運動前';

  @override
  String get mealPostWorkout => '運動後';

  @override
  String get healthLogWorkoutTitle => '運動を記録';

  @override
  String get healthLogCardioTitle => '有酸素運動を記録';

  @override
  String get healthLogMealTitle => '食事を記録';

  @override
  String get healthLogVitalTitle => '測定を記録';

  @override
  String get healthLogSheetSubtitle => '入力した内容だけを保存し、推計は行いません。';

  @override
  String get healthFieldName => '名前（任意）';

  @override
  String get healthFieldDurationMin => '時間（分）';

  @override
  String get healthFieldCaloriesKcal => 'カロリー（kcal）';

  @override
  String get healthFieldActivityName => '活動';

  @override
  String get healthFieldDistanceKm => '距離（km、任意）';

  @override
  String get healthFieldProteinG => 'たんぱく質（g）';

  @override
  String get healthFieldCarbsG => '炭水化物（g）';

  @override
  String get healthFieldFatG => '脂質（g）';

  @override
  String get healthFieldValue => '測定値';

  @override
  String get healthLogSave => '保存';

  @override
  String get healthLogPositiveNumber => '0より大きい数値を入力してください';

  @override
  String get healthLogSavedSnack => '保存済み';

  @override
  String get healthLogFailedSnack => '保存できませんでした。何も書き込まれていません。再試行してください。';

  @override
  String get commonNotSavedSnack => '適用できませんでした。変更は行われていません。再試行してください。';

  @override
  String get healthVitalRestingHr => '安静時心拍数';

  @override
  String get healthVitalSystolic => '収縮期';

  @override
  String get healthVitalDiastolic => '拡張期';

  @override
  String get healthTrainingTypeHiit => 'HIIT';

  @override
  String get healthTrainingTypeMobility => '可動域';

  @override
  String get healthTrainingTypeOther => 'その他';

  @override
  String healthTrainingSessionsCount(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0セッション · $minutes分';
  }

  @override
  String get healthBodyCompAllMeasurements => 'すべての測定';

  @override
  String healthBodyCompLatest(String date) {
    return '最新：$date';
  }

  @override
  String get healthStatWaist => 'ウエスト';

  @override
  String healthMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '食事$count件',
      one: '食事1件',
    );
    return '$_temp0';
  }

  @override
  String weeklyRangeLabel(String start, String end) {
    return '$start〜$end';
  }

  @override
  String get weeklyPrevWeek => '前の週';

  @override
  String get weeklyNextWeek => '次の週';

  @override
  String get weeklyMetricSleep => '平均睡眠時間';

  @override
  String get weeklyMetricWater => '水分';

  @override
  String get weeklyMetricFocus => '集中時間';

  @override
  String get monthlySummarySection => '月間のまとめ';

  @override
  String get weeklyMetricHabits => '習慣';

  @override
  String weeklyValueCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0回完了';
  }

  @override
  String get weeklyMetricRoutines => 'ルーティンの達成率';

  @override
  String get weeklyMetricAlignment => '価値観との一致';

  @override
  String get weeklyMetricJournal => '日記の件数';

  @override
  String weeklyValueHours(String hours) {
    return '$hours時間';
  }

  @override
  String weeklyValueLiters(String liters) {
    return '${liters}L';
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
    return '$start〜$endのメモより';
  }

  @override
  String get lifeFreedomEmptyMessage =>
      '経済的自由シミュレーターは、実際の純資産と貯蓄データを使用します。家計で資産と毎月の貯蓄額を追加すると、経済的自由を達成する時期がここに表示されます。';

  @override
  String get lifeProjectMilestonesEmpty =>
      '節目の目標はまだありません。プロジェクトを編集して目標を追加してください。';

  @override
  String get lifeProjectResourcesEmpty => '必要なリソースはまだありません。予算や時間などを追加してください。';

  @override
  String lifeProjectDeadline(String date) {
    return '締め切り：$date';
  }

  @override
  String get alignSuggestPushTask => '重要なタスクを一つ進めましょう。';

  @override
  String get alignSuggestFixPhysical => '身体のためのルーティンを整えましょう。';

  @override
  String get alignSuggestControlSpending => '支出を管理しましょう。';

  @override
  String get alignSuggestLogGoals => '長期目標に向けた取り組みを何か記録しましょう。';

  @override
  String get alignSuggestImproveSleep => '睡眠の質を改善しましょう。';

  @override
  String get alignSuggestSolidDiscipline => '今日はしっかりと自己管理できています。';

  @override
  String get alignSuggestStartLogging => '今日は一つ記録しましょう。スコアは、実際の記録から始まります。';

  @override
  String get alignNoDataYet => 'データなし';

  @override
  String lifeAlignmentScaleCaption(String score) {
    return '1 — 目標から離れている · 10 — 完全に沿っている · 今日$score';
  }

  @override
  String get profileChronicDiabetes => '糖尿病';

  @override
  String get profileChronicHypertension => '高血圧';

  @override
  String get profileChronicAsthma => '喘息';

  @override
  String get profileChronicHeart => '心疾患';

  @override
  String get profileChronicThyroid => '甲状腺';

  @override
  String get profileChronicOther => 'その他';

  @override
  String get profileFieldSelectPlaceholder => '選択…';

  @override
  String get backupTitle => 'バックアップと復元';

  @override
  String get backupLoadingTitle => '読み込み中';

  @override
  String get backupLoadingMessage => 'バックアップツールを準備中…';

  @override
  String get backupToolsUnavailable => 'バックアップツールを利用できません';

  @override
  String get backupSectionBackup => 'バックアップ';

  @override
  String get backupPartialScopeNotice =>
      '測定のカテゴリ、記録、計画、日記、削除記録のみが含まれます。各モジュールのデータベースやその他のアプリデータは含まれません。LifeOS全体の完全なバックアップではありません。';

  @override
  String get backupLocalFileNotice =>
      '書き出すJSONファイルは暗号化されません。この端末のLifeOS内に保存されます。この画面からファイルを共有したり、iCloudやGoogle Driveに転送したりすることはありません。アプリの削除や端末の紛失により、このコピーも失われる場合があります。';

  @override
  String get backupExportToFile => 'バックアップをファイルに書き出す';

  @override
  String backupExportedTo(String path) {
    return '$pathに書き出しました';
  }

  @override
  String backupLastExport(String path) {
    return '前回の書き出し：$path';
  }

  @override
  String backupExportedAt(String dateTime) {
    return '書き出し日時：$dateTime';
  }

  @override
  String get backupSectionRestore => '復元';

  @override
  String get backupRestoreMode => '復元モード';

  @override
  String get backupModeReplace => '置き換え';

  @override
  String get backupFilePickerUnsupported => 'ファイル選択はまだ対応していません';

  @override
  String get backupChooseFile => 'バックアップファイルを選択';

  @override
  String get backupPasteFilePath => 'ファイルパスを貼り付け';

  @override
  String get backupLoadPreview => 'プレビューを読み込む';

  @override
  String get backupReplaceWarning => '置き換えると、端末内のデータが上書きされます。';

  @override
  String get backupRestoreButton => 'バックアップを復元';

  @override
  String get backupPreviewTitle => 'プレビュー';

  @override
  String backupPreviewSchema(String version) {
    return 'スキーマ：$version';
  }

  @override
  String backupPreviewExportedAt(String date) {
    return '書き出し日：$date';
  }

  @override
  String backupPreviewCategories(int count) {
    return 'カテゴリ：$count件';
  }

  @override
  String backupPreviewEntries(int count) {
    return '記録：$count件';
  }

  @override
  String backupPreviewPlans(int count) {
    return '計画：$count件';
  }

  @override
  String backupPreviewNotes(int count) {
    return '日記：$count件';
  }

  @override
  String backupPreviewSkippedInvalid(int count) {
    return '無効のため除外：$count件';
  }

  @override
  String get backupRestoreDialogTitle => 'バックアップを復元しますか？';

  @override
  String get backupRestoreDialogBody =>
      '端末内のデータが置き換えられます。安全なバックアップがあることを確認してください。';

  @override
  String get backupCancel => 'キャンセル';

  @override
  String get backupRestoreConfirm => '復元';

  @override
  String get backupRestoreCompleted => '復元が完了しました';

  @override
  String get privacyTitle => 'プライバシーとデータ';

  @override
  String get privacyYourDataTitle => 'あなたのデータ';

  @override
  String get privacyYourDataBody1 => 'LifeOSは主に端末内にデータを保存します。';

  @override
  String get privacyYourDataBody2 => '記録、カテゴリ、計画、メモは、アプリのストレージを使って端末内に保存されます。';

  @override
  String get privacyYourDataBody3 =>
      '任意の同期、オンラインAI、外部データソース、クラッシュレポートは、それぞれの設定や承認に従って提供元にデータを送信する場合があります。';

  @override
  String get privacySyncTitle => '同期（任意）';

  @override
  String get privacySyncBody1 =>
      'ログインしたアカウントでクラウド同期を有効にすると、対応する測定と記録がそのアカウントにコピーされます。';

  @override
  String get privacySyncBody2 =>
      '同期は完全なバックアップではありません。更新や削除によって、複数端末の記録が置き換えられる場合があります。';

  @override
  String get privacySyncBody3 => '同期を有効にせずにLifeOSを利用できます。';

  @override
  String get privacyBackupTitle => 'バックアップと書き出し';

  @override
  String get privacyBackupBody1 => 'バックアップツールは、バックアップ画面に示す対応データを書き出します。';

  @override
  String get privacyBackupBody2 =>
      'バックアップ画面には、対象範囲とファイルの保存先が表示されます。書き出したファイルは、クラウド同期とは別のものです。';

  @override
  String get privacyBackupBody3 => '書き出したファイルには、機微な情報が含まれる場合があります。';

  @override
  String get privacyLogsTitle => 'ログと診断情報';

  @override
  String get privacyLogsBody1 => '問題の診断に役立てるため、LifeOSは技術ログを端末内に保存します。';

  @override
  String get privacyLogsBody2 => '端末内ログの詳しさと、クラッシュレポートの送信は、別々の設定です。';

  @override
  String get privacyDiagnosticsLogsLabel => '診断ログ';

  @override
  String get privacyVerbosityQuiet => '簡易';

  @override
  String get privacyVerbosityNormal => '標準';

  @override
  String get privacyVerbosityVerbose => '詳細';

  @override
  String get privacyVerbosityHelp => '簡易では警告とエラーのみを記録します。詳細では、サポート用の情報が追加されます。';

  @override
  String get privacyCrashReportsTitle => 'クラッシュレポート';

  @override
  String get privacyCrashReportsBody =>
      '明示的に有効にするまで、クラッシュレポートは送信されません。送信前にユーザーとメールアドレスの項目は削除されますが、技術的なエラーの情報は残る場合があります。後から無効にできます。';

  @override
  String get privacyCrashReportsToggle => '任意のクラッシュレポートを送信';

  @override
  String get privacyControlTitle => '自分で管理';

  @override
  String get privacyControlBody1 => 'いつでもデータを削除・アーカイブ';

  @override
  String get privacyControlBody2 => 'データを書き出し・復元';

  @override
  String get privacyControlBody3 => '同期を無効化';

  @override
  String get privacyControlBody4 => 'ログを消去';

  @override
  String get privacyPolicyTitle => 'プライバシーポリシー';

  @override
  String get privacyPolicyButton => 'プライバシーポリシーを見る';

  @override
  String get healthConnectAppleHealthDescription => 'Appleヘルスケアと連携して、データを自動同期';

  @override
  String get healthConnectHealthConnectDescription =>
      'Google Health Connectと連携して、データを自動同期';

  @override
  String healthConnectLastSync(String time) {
    return '前回の同期：$time';
  }

  @override
  String get healthConnectDataPermissions => 'データのアクセス権';

  @override
  String healthConnectPermissionDenied(String metric) {
    return '$metricへのアクセスが拒否されました';
  }

  @override
  String get healthConnectConflictResolutionTitle => 'データの競合解決';

  @override
  String get healthConnectConflictResolutionDescription =>
      '同じ指標に手動と自動のデータがある場合：';

  @override
  String get healthConnectPreferAutomaticLabel => '自動を優先（初期設定）';

  @override
  String get healthConnectPreferAutomaticDescription =>
      'ウェアラブル端末やAPIのデータを使います。手動の記録は参考用に保持します。';

  @override
  String get healthConnectPreferManualLabel => '手動を優先';

  @override
  String get healthConnectPreferManualDescription =>
      '両方がある場合、手動の記録を自動データより優先します。';

  @override
  String get healthConnectMetricSteps => '歩数';

  @override
  String get healthConnectMetricWorkouts => '運動';

  @override
  String get healthConnectMetricActiveMinutes => '活動時間';

  @override
  String get healthConnectMetricSleepDuration => '睡眠時間';

  @override
  String get healthConnectMetricSleepStages => '睡眠の段階';

  @override
  String get healthConnectMetricRestingHeartRate => '安静時心拍数';

  @override
  String get healthConnectMetricHrv => 'HRV（RMSSD）';

  @override
  String get healthConnectMetricSpo2 => 'SpO2';

  @override
  String get healthConnectMetricBloodPressure => '血圧';

  @override
  String get quickAddTitle => 'クイック追加';

  @override
  String quickAddDateLabel(String date) {
    return '日付：$date';
  }

  @override
  String get quickAddEmptyTitle => 'ピン留めしたカテゴリはありません';

  @override
  String get quickAddEmptyMessage => 'クイック追加を使うには、カテゴリをピン留めしてください。';

  @override
  String get quickAddAddAllFilled => '入力済みをすべて追加';

  @override
  String get quickAddNothingToAdd => '追加する内容がありません';

  @override
  String quickAddAddedEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0件の記録を追加しました';
  }

  @override
  String get quickAddInvalidNumber => '無効な数値';

  @override
  String get quickAddNoteTooltip => 'メモ';

  @override
  String get quickAddDone => '完了';

  @override
  String get quickAddTextLabel => 'テキスト';

  @override
  String get quickAddValueLabel => '値';

  @override
  String get quickAddNoteLabel => 'メモ';

  @override
  String quickAddAddedSingle(String title) {
    return '追加しました：$title';
  }

  @override
  String get quickAddAddButton => '追加';

  @override
  String get quickAddUndo => '取り消す';

  @override
  String get quickAddUndone => '取り消しました';

  @override
  String get educationWeeklyReviewCoachEmpty =>
      '学習の記録が増えると、そのデータをもとにメンターが個別の提案を行うようになります。';

  @override
  String get healthScoreEmptyMessage =>
      'コンディションスコアは、実際のヘルスデータから算出されます。Appleヘルスケアと連携するか、睡眠・活動・HRVを記録すると、ここにスコアが表示されます。';

  @override
  String get healthScoreEmptyCta => 'ヘルスデータと連携';

  @override
  String get financeDeleteConfirmTitle => '削除しますか？';

  @override
  String get financeDeleteConfirmBody => 'この項目を削除してもよろしいですか？ この操作は取り消せません。';

  @override
  String get financeDeleteCancel => 'キャンセル';

  @override
  String get financeDeleteConfirm => '削除';

  @override
  String get healthStressHistoryEmpty => 'ストレスの記録はまだありません';

  @override
  String get healthTrainingEmpty => 'トレーニングプログラムはまだありません。最初のプログラムを追加しましょう。';

  @override
  String get healthTrainingNewProgram => '新しいプログラム';

  @override
  String get healthTrainingEditProgram => 'プログラムを編集';

  @override
  String get healthTrainingProgramName => 'プログラム名';

  @override
  String get healthTrainingTypeStrength => '筋力';

  @override
  String get healthTrainingTypeCardio => '有酸素運動';

  @override
  String get healthTrainingTypeStretch => 'ストレッチ';

  @override
  String get healthTrainingTypeSport => 'スポーツ';

  @override
  String get healthTrainingWeeklyFrequency => '一週間の頻度';

  @override
  String get healthTrainingDurationMin => '時間（分）';

  @override
  String get healthTrainingIntensityLow => '低強度';

  @override
  String get healthTrainingIntensityModerate => '中程度';

  @override
  String get healthTrainingIntensityHigh => '高強度';

  @override
  String get healthTrainingNotes => 'メモ';

  @override
  String get healthTrainingActive => '実施中';

  @override
  String get healthTrainingCancel => 'キャンセル';

  @override
  String get healthTrainingSave => '保存';

  @override
  String get healthTrainingUnnamed => '名前なし';

  @override
  String get healthTrainingPerWeekShort => '回／週';

  @override
  String get healthTrainingMinutesShort => '分';

  @override
  String get healthNutritionEmpty => '食事プランはまだありません。最初のプランを追加しましょう。';

  @override
  String get healthNutritionAddPlan => 'プランを追加';

  @override
  String get healthNutritionNewPlan => '新しいプラン';

  @override
  String get healthNutritionEditPlan => 'プランを編集';

  @override
  String get healthNutritionPlanName => 'プラン名';

  @override
  String get healthNutritionTypeDaily => '毎日';

  @override
  String get healthNutritionTypeWeekly => '毎週';

  @override
  String get healthNutritionTargetCalories => '目標カロリー';

  @override
  String get healthNutritionProteinG => 'たんぱく質（g）';

  @override
  String get healthNutritionCarbsG => '炭水化物（g）';

  @override
  String get healthNutritionFatsG => '脂質（g）';

  @override
  String get healthNutritionMealsPerDay => '一日あたりの食事回数';

  @override
  String healthNutritionMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '食事$_temp0回';
  }

  @override
  String get healthNutritionNotes => 'メモ';

  @override
  String get healthNutritionActive => '実施中';

  @override
  String get healthNutritionCancel => 'キャンセル';

  @override
  String get healthNutritionSave => '保存';

  @override
  String get healthNutritionUnnamed => '名前なし';

  @override
  String get healthNutritionKcalShort => 'kcal';

  @override
  String get healthMedsEmpty => '薬やサプリメントはまだありません。最初の項目を追加しましょう。';

  @override
  String get healthMedsAddItem => '薬・サプリメントを追加';

  @override
  String get healthMedsNewItem => '新しい項目';

  @override
  String get healthMedsEditItem => '項目を編集';

  @override
  String get healthMedsName => '名前';

  @override
  String get healthMedsTypeMedication => '薬';

  @override
  String get healthMedsTypeSupplement => 'サプリメント';

  @override
  String get healthMedsDose => '服用量';

  @override
  String get healthMedsFrequencyDaily => '毎日';

  @override
  String get healthMedsFrequencyWeekly => '毎週';

  @override
  String get healthMedsNotes => 'メモ';

  @override
  String get healthMedsActive => '服用中';

  @override
  String get healthMedsCancel => 'キャンセル';

  @override
  String get healthMedsSave => '保存';

  @override
  String get healthMedsUnnamed => '名前なし';

  @override
  String get healthRoutineEmpty => 'ルーティンはまだありません。最初のルーティンを追加しましょう。';

  @override
  String get healthRoutineAddRoutine => 'ルーティンを追加';

  @override
  String get healthRoutineNewRoutine => '新しいルーティン';

  @override
  String get healthRoutineEditRoutine => 'ルーティンを編集';

  @override
  String get healthRoutineName => 'ルーティン名';

  @override
  String get healthRoutineTypeDaily => '毎日';

  @override
  String get healthRoutineTypeWeekly => '毎週';

  @override
  String get healthRoutineCategoryHealth => '健康';

  @override
  String get healthRoutineCategoryMindset => '考え方';

  @override
  String get healthRoutineCategoryMobility => '可動域';

  @override
  String get healthRoutineCategoryRecovery => '回復';

  @override
  String get healthRoutineNotes => 'メモ';

  @override
  String get healthRoutineReminder => 'リマインダー';

  @override
  String get healthRoutineActive => '実施中';

  @override
  String get healthRoutineCancel => 'キャンセル';

  @override
  String get healthRoutineSave => '保存';

  @override
  String get healthRoutineUnnamed => '名前なし';

  @override
  String get healthRecoveryScreenTitle => '回復センター';

  @override
  String get healthRecoveryLogTooltip => '睡眠データを記録';

  @override
  String get healthRecoveryAasmDisclaimer =>
      '睡眠スコアはAASMの推奨事項に基づきます。HRVと安静時心拍数は、万人に共通のしきい値ではなく、個人の基準値の推移を使います。';

  @override
  String get healthRecoveryEmpty =>
      '回復データはまだありません。睡眠、HRV、心拍数を記録して、回復の分析を確認しましょう。';

  @override
  String get healthRecoveryEmptyCta => '睡眠データを記録';

  @override
  String get healthRecoverySleepError => '睡眠データの読み込みエラー';

  @override
  String get healthRecoverySleepDurationTitle => '睡眠時間';

  @override
  String healthRecoverySevenDayAvg(String hours) {
    return '7日平均：$hours時間';
  }

  @override
  String get healthRecoveryMeetsAasm => 'AASM基準を満たす';

  @override
  String get healthRecoveryBelowAasm => 'AASM基準（7時間以上）未満';

  @override
  String get healthRecoverySleepDebtTitle => '睡眠負債（7日間）';

  @override
  String healthRecoverySleepDebtValue(String hours) {
    return 'AASMの目標まで$hours時間不足';
  }

  @override
  String get healthRecoveryHrvTitle => 'HRV（RMSSD）の基準値';

  @override
  String get healthRecoveryHrvNote => '個人の21日間の基準値です。共通のしきい値は適用しません。';

  @override
  String get healthRecoveryRhrTitle => '安静時心拍数の基準値';

  @override
  String get healthRecoveryRhrNote => '安静時心拍数が個人の基準値より高い場合、回復が不十分な可能性があります。';

  @override
  String get healthRecoveryUnitMs => 'ms';

  @override
  String get healthRecoveryUnitBpm => 'bpm';

  @override
  String healthRecoveryCurrentValue(String value, String unit) {
    return '現在：$value $unit';
  }

  @override
  String healthRecoveryBaselineValue(String value, String unit) {
    return '基準値：$value $unit';
  }

  @override
  String get healthRecoveryReadinessTitle => 'コンディションスコア';

  @override
  String get healthStressScreenTitle => 'ストレスと心';

  @override
  String get healthStressLogTooltip => 'ストレスデータを記録';

  @override
  String get healthStressPss10Title => 'PSS-10 ストレスの感じ方に関する質問票';

  @override
  String healthStressPss10LatestScore(int score) {
    return '最新のスコア：$score/40';
  }

  @override
  String healthStressPss10Completed(String date) {
    return '完了日：$date';
  }

  @override
  String get healthStressPss10Citation =>
      'PSS-10は、自己申告によるストレスの感じ方を測ります。診断やスコアの判定基準値を示すものではありません。';

  @override
  String get healthStressDailyLogTitle => '毎日のストレス記録';

  @override
  String healthStressDailySummary(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '今週：記録$_temp0件、$average';
  }

  @override
  String get healthStressDailyHint => '毎日すばやく入力（0〜10）。PSS-10がない場合に使います。';

  @override
  String get healthStressLogToday => '今日のストレスを記録';

  @override
  String get healthStressBreathworkTitle => '呼吸法と瞑想';

  @override
  String healthStressBreathworkSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '今週$_temp0セッション';
  }

  @override
  String get healthStressBreathworkNote => '行動による補正：ストレススコアに最大＋5点を加算（上限あり）';

  @override
  String get healthStressMoodTitle => '気分と認知';

  @override
  String get healthStressMoodEmpty => 'この期間の気分の記録はありません。「今日」画面から記録してください。';

  @override
  String get healthStressMoodSummaryTitle => '気分のまとめ';

  @override
  String healthStressMoodCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'この期間の気分の記録$_temp0件';
  }

  @override
  String get healthStressCorrelationTitle => '相関の分析';

  @override
  String get healthStressCorrelationEmpty =>
      '十分なデータが集まると、ストレス・睡眠・HRVの相関がここに表示されます。';

  @override
  String get healthStressCorrelationNote =>
      '相関は因果関係を意味しません。ここに示すのは観察された傾向だけです。';

  @override
  String get healthPss10ResultDisclaimer =>
      'このスコアは過去一か月の自覚的ストレスを示し、臨床診断ではありません。強いストレスを感じている場合は、医療専門家への相談をご検討ください。';

  @override
  String get healthPss10Reference =>
      '参考文献：Cohen, S., Kamarck, T., & Mermelstein, R. (1983). A global measure of perceived stress. Journal of Health and Social Behavior, 24(4), 385-396.';

  @override
  String get healthPss10OptionNever => 'まったくない';

  @override
  String get healthPss10OptionAlmostNever => 'ほとんどない';

  @override
  String get healthPss10OptionSometimes => 'ときどきある';

  @override
  String get healthPss10OptionFairlyOften => 'よくある';

  @override
  String get healthPss10OptionVeryOften => '非常によくある';

  @override
  String get healthPss10Question1 => '過去一か月に、予期せぬ出来事で動揺したことは、どのくらいありましたか？';

  @override
  String get healthPss10Question2 =>
      '過去一か月に、人生で大切なことを自分でコントロールできないと感じたことは、どのくらいありましたか？';

  @override
  String get healthPss10Question3 =>
      '過去一か月に、神経質になったり、ストレスを感じたりしたことは、どのくらいありましたか？';

  @override
  String get healthPss10Question4 =>
      '過去一か月に、自分の問題に対処する力に自信を持てたことは、どのくらいありましたか？';

  @override
  String get healthPss10Question5 =>
      '過去一か月に、物事が思いどおりに進んでいると感じたことは、どのくらいありましたか？';

  @override
  String get healthPss10Question6 =>
      '過去一か月に、やるべきことすべてに対処できないと感じたことは、どのくらいありましたか？';

  @override
  String get healthPss10Question7 => '過去一か月に、日々のいら立ちを抑えられたことは、どのくらいありましたか？';

  @override
  String get healthPss10Question8 => '過去一か月に、物事をうまく扱えていると感じたことは、どのくらいありましたか？';

  @override
  String get healthPss10Question9 =>
      '過去一か月に、自分ではコントロールできないことに腹が立ったことは、どのくらいありましたか？';

  @override
  String get healthPss10Question10 =>
      '過去一か月に、困難が積み重なりすぎて乗り越えられないと感じたことは、どのくらいありましたか？';

  @override
  String get healthTimelinePreventiveTitle => '予防的な検診';

  @override
  String get healthTimelineDueOverdue => '時期到来・期限超過';

  @override
  String get healthTimelineUpcoming => '今後の予定';

  @override
  String get healthTimelineHistory => '履歴';

  @override
  String get healthTimelinePreventiveDisclaimer =>
      '一般的な健康意識向上のためのリマインダーです。個別の推奨事項は医療従事者にご相談ください。';

  @override
  String get healthAnalyticsCorrelationTitle => '相関行列';

  @override
  String get healthAnalyticsNeedsMoreData => '分析には少なくとも数週間分のデータが必要です';

  @override
  String get healthAnalyticsPerformanceTitle => 'パフォーマンス分析';

  @override
  String get healthAnalyticsNoPerformanceIssues => 'パフォーマンス上の問題は検出されていません';

  @override
  String get healthAnalyticsDeficiencyTitle => '不足の検出';

  @override
  String get healthAnalyticsNoDeficiencies => '不足は検出されていません';

  @override
  String get healthAnalyticsInjuryTitle => 'けがの予測';

  @override
  String get healthAnalyticsLoadError => 'データを読み込めませんでした';

  @override
  String get healthFitnessLoadError => 'データを読み込めませんでした';

  @override
  String get educationAnalyticsEmpty =>
      '学習の記録はまだありません。科目を追加してセッションを記録すると、ここに分析が表示されます。';

  @override
  String get educationAnalyticsNoSubjects => 'この期間の学習記録はありません。';

  @override
  String get educationAnalyticsError => '分析を読み込めませんでした。';

  @override
  String get educationAnalyticsUnitHours => '時間';

  @override
  String get educationAnalyticsUnitDays => '日';

  @override
  String get trackersTitle => '測定';

  @override
  String get trackersAddTooltip => '測定を追加';

  @override
  String get trackersSegmentActive => '使用中';

  @override
  String get trackersSegmentArchived => 'アーカイブ済み';

  @override
  String get trackersEmptyActive => '測定はまだありません。';

  @override
  String get trackersEmptyArchived => 'アーカイブした測定はありません。';

  @override
  String get trackersMenuEdit => '編集';

  @override
  String get trackersMenuPin => 'ピン留め';

  @override
  String get trackersMenuUnpin => 'ピン留め解除';

  @override
  String get trackersMenuMoveUp => 'ピン留めを上へ移動';

  @override
  String get trackersMenuMoveDown => 'ピン留めを下へ移動';

  @override
  String get trackersMenuArchive => 'アーカイブ';

  @override
  String get trackersMenuUnarchive => 'アーカイブ解除';

  @override
  String get trackersMaxPinned => 'ピン留めは最大6件です';

  @override
  String get trackersInvalidTarget => '無効な目標値';

  @override
  String get trackersSheetNewTitle => '新しい測定';

  @override
  String get trackersSheetEditTitle => '測定を編集';

  @override
  String get trackersFieldTitle => 'タイトル';

  @override
  String get trackersFieldValueType => '値の種類';

  @override
  String get trackersFieldUnit => '単位（任意）';

  @override
  String get trackersFieldEnableTarget => '目標を有効にする';

  @override
  String get trackersFieldTargetValue => '目標値';

  @override
  String get trackersFieldTargetDirection => '目標の方向';

  @override
  String get trackersFieldAggregation => '集計方法';

  @override
  String get trackersFieldScaleMin => '尺度の最小値';

  @override
  String get trackersFieldScaleMax => '尺度の最大値';

  @override
  String get trackersFieldIcon => 'アイコン';

  @override
  String get trackersFieldColor => '色';

  @override
  String get trackersDirectionAtLeast => '以上';

  @override
  String get trackersDirectionAtMost => '以下';

  @override
  String get trackersDirectionExact => '一致';

  @override
  String get trackersAggregationSum => '合計';

  @override
  String get trackersAggregationAverage => '平均';

  @override
  String get trackersAggregationLast => '最後の値';

  @override
  String get trackersButtonCancel => 'キャンセル';

  @override
  String get trackersButtonSave => '保存';

  @override
  String get trackersTypeBoolean => 'はい/いいえ';

  @override
  String get trackersTypeText => 'テキスト';

  @override
  String get trackersTypeScale => '尺度';

  @override
  String get trackersTypeNumeric => '数値';

  @override
  String trackersTypeNumericWithUnit(String unit) {
    return '数値（$unit）';
  }

  @override
  String get trackersIconFitness => '体力';

  @override
  String get trackersIconFood => '食事';

  @override
  String get trackersIconMoney => 'お金';

  @override
  String get trackersIconRead => '読書';

  @override
  String get trackersIconMood => '気分';

  @override
  String get trackersIconWater => '水分';

  @override
  String get trackersIconSleep => '睡眠';

  @override
  String get trackersIconCheck => 'チェック';

  @override
  String get trackersIconStar => '星';

  @override
  String get trackersColorDefault => '標準';

  @override
  String get trackersColorBlue => '青';

  @override
  String get trackersColorGreen => '緑';

  @override
  String get trackersColorOrange => 'オレンジ';

  @override
  String get trackersColorPurple => '紫';

  @override
  String get trackersColorPink => 'ピンク';

  @override
  String get trackersColorRed => '赤';

  @override
  String get trackersColorTeal => '青緑';

  @override
  String get trackerDetailDeletedEntriesTitle => '削除した記録';

  @override
  String get trackerDetailDeletedEntriesEmpty => '復元できる削除済みの記録はありません。';

  @override
  String get trackerDetailRestoreEntry => '記録を復元';

  @override
  String get trackerDetailRestoreExplanation =>
      '復元すると、同じ値、日付、メモの記録がこの測定に再び追加されます。';

  @override
  String get trackerDetailTitle => '測定';

  @override
  String get trackerDetailNotFound => '測定が見つかりません';

  @override
  String get trackerDetailAddEntryTooltip => '記録を追加';

  @override
  String get trackerDetailEmptyEntries => '記録がまだありません。';

  @override
  String get trackerDetailMenuEdit => '編集';

  @override
  String get trackerDetailMenuDelete => '削除';

  @override
  String get trackerDetailDeleteDialogTitle => '記録を削除しますか？';

  @override
  String get trackerDetailDeleteDialogBody => 'この記録を測定から削除します。';

  @override
  String get trackerDetailButtonCancel => 'キャンセル';

  @override
  String get trackerDetailButtonDelete => '削除';

  @override
  String get trackerDetailButtonSave => '保存';

  @override
  String get trackerDetailEntrySheetNewTitle => '新しい記録';

  @override
  String get trackerDetailEntrySheetEditTitle => '記録を編集';

  @override
  String get trackerDetailPickDate => '日付を選択';

  @override
  String get trackerDetailPickTime => '時刻を選択';

  @override
  String get trackerDetailEntryDone => '完了';

  @override
  String trackerDetailEntryValueWithUnit(String unit) {
    return '値（$unit）';
  }

  @override
  String get trackerDetailEntryFieldText => 'テキスト';

  @override
  String get trackerDetailEntryFieldValue => '値';

  @override
  String trackerDetailEntryFieldValueWithUnit(String unit) {
    return '値（$unit）';
  }

  @override
  String get trackerDetailEntryFieldNote => 'メモ（任意）';

  @override
  String get trackerDetailValueDone => '完了';

  @override
  String get trackerDetailValueNotDone => '未完了';

  @override
  String get trackerDetailValueText => 'テキスト';

  @override
  String get trackerDetailTypeBoolean => 'はい/いいえ';

  @override
  String get trackerDetailTypeText => 'テキスト';

  @override
  String get trackerDetailTypeScale => '尺度';

  @override
  String get trackerDetailTypeNumeric => '数値';

  @override
  String trackerDetailTypeNumericWithUnit(String unit) {
    return '数値（$unit）';
  }

  @override
  String get archiveTitle => 'アーカイブセンター';

  @override
  String get archiveActionCancel => 'キャンセル';

  @override
  String get archiveActionSelect => '選択';

  @override
  String get archiveSearchLabel => 'アーカイブしたカテゴリを検索';

  @override
  String get archiveEmptyTitle => 'アーカイブしたカテゴリはありません';

  @override
  String get archiveEmptyMessage => 'アーカイブしたカテゴリがここに表示されます。';

  @override
  String archiveArchivedOn(String date) {
    return 'アーカイブ日：$date';
  }

  @override
  String get archiveMenuUnarchive => 'アーカイブ解除';

  @override
  String get archiveMenuDeletePermanently => '完全に削除';

  @override
  String archiveSelectedCount(int count) {
    return '選択中：$count件';
  }

  @override
  String get archiveBulkDelete => '削除';

  @override
  String archiveBulkUnarchive(int count) {
    return 'アーカイブ解除（$count件）';
  }

  @override
  String archiveUnarchiveOneTitle(String title) {
    return '「$title」のアーカイブを解除しますか？';
  }

  @override
  String get archiveUnarchiveManyTitle => '選択したカテゴリのアーカイブを解除しますか？';

  @override
  String get archiveDialogCancel => 'キャンセル';

  @override
  String get archiveDialogUnarchive => 'アーカイブ解除';

  @override
  String get archiveDialogDeletePermanently => '完全に削除';

  @override
  String archiveDeleteOneTitle(String title) {
    return '「$title」を完全に削除しますか？';
  }

  @override
  String get archiveDeleteOneBody =>
      'この操作は取り消せません。この測定と、その記録・計画が削除されます。クラウドでの削除には接続が必要で、確認されるまで保留になります。';

  @override
  String archiveDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0件のカテゴリを完全に削除しますか？';
  }

  @override
  String get archiveDeleteManyBody =>
      'この操作は取り消せません。これらの測定と、その記録・計画が削除されます。クラウドでの削除には接続が必要で、確認されるまで保留になります。';

  @override
  String get archiveRemotePending =>
      'クラウドでの削除はまだ確認されていません。インターネットに接続して再試行してください。';

  @override
  String get archiveDeletedLocally => 'この端末から削除しました。クラウドでの削除は保留中です。';

  @override
  String get archiveRemoteConfirmed => 'クラウドでの削除を確認しました。';

  @override
  String get archiveSelectionChanged => 'アーカイブの内容が変わりました。選択を確認して、再試行してください。';

  @override
  String get archiveSnackRestored => '復元しました';

  @override
  String get archiveSnackDeleted => '完全に削除しました';

  @override
  String archiveSnackDeletedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0件のカテゴリを完全に削除しました';
  }

  @override
  String get archiveDateToday => '今日';

  @override
  String get archiveDateYesterday => '昨日';

  @override
  String archiveDateDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0日前';
  }

  @override
  String archiveDateOn(int year, int month, int day) {
    return '$year年$month月$day日';
  }

  @override
  String get exportTitle => '書き出し';

  @override
  String get exportSectionFormat => '形式';

  @override
  String get exportSectionCategory => 'カテゴリ';

  @override
  String get exportSectionDateRange => '期間';

  @override
  String get exportSectionPreview => 'プレビュー';

  @override
  String get exportAllCategories => 'すべてのカテゴリ';

  @override
  String exportCategoryArchivedSuffix(String title) {
    return '$title（アーカイブ済み）';
  }

  @override
  String get exportFieldCategory => 'カテゴリ';

  @override
  String get exportIncludeArchived => 'アーカイブしたカテゴリを含める';

  @override
  String get exportRangeCustom => 'カスタム';

  @override
  String exportPreviewWillExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '書き出し予定：記録$_temp0件';
  }

  @override
  String exportPreviewSkipped(int count) {
    return '無効のため除外：$count件';
  }

  @override
  String exportPreviewRange(String start, String end) {
    return '期間：$start → $end';
  }

  @override
  String exportPreviewCategory(String label) {
    return 'カテゴリ：$label';
  }

  @override
  String get exportButtonExport => 'ファイルに書き出す';

  @override
  String get exportButtonExporting => '書き出し中…';

  @override
  String get exportLastPathTitle => '前回の書き出し先';

  @override
  String get exportCopyPath => 'パスをコピー';

  @override
  String get exportSnackPathCopied => 'パスをコピーしました';

  @override
  String get exportErrorTitle => '書き出しに失敗しました';

  @override
  String get exportSnackFailed => '書き出しに失敗しました';

  @override
  String get exportSnackDone => '書き出しました';

  @override
  String get searchTitle => '検索';

  @override
  String searchTabEntries(int count) {
    return '記録（$count件）';
  }

  @override
  String searchTabCategories(int count) {
    return 'カテゴリ（$count件）';
  }

  @override
  String get searchLoadingTitle => '読み込み中';

  @override
  String get searchLoadingMessage => '検索を準備中…';

  @override
  String get searchTypeToSearchTitle => '入力して検索';

  @override
  String get searchEntriesHint => 'メモ、値、カテゴリで記録を検索します。';

  @override
  String get searchCategoriesHint => 'タイトルでカテゴリを検索します。';

  @override
  String get searchNoResultsTitle => '結果がありません';

  @override
  String get searchNoResultsMessage => '別の言葉で検索してください。';

  @override
  String get searchAreasOffNote => 'オフになっているメモリーのカテゴリの記録は検索されません。';

  @override
  String get searchAreasOffOpen => 'メモリーの設定を開く';

  @override
  String searchShowingLatest(int count) {
    return '最新$count件を表示中（条件を絞ると、ほかの結果も確認できます）';
  }

  @override
  String get searchFieldLabel => '検索';

  @override
  String get searchFilterAll => 'すべて';

  @override
  String get searchFilterCustom => 'カスタム';

  @override
  String get searchIncludeArchived => 'アーカイブを含める';

  @override
  String get searchFieldCategory => 'カテゴリ';

  @override
  String get searchAllCategories => 'すべてのカテゴリ';

  @override
  String get searchCategoryArchived => 'アーカイブ済み';

  @override
  String get searchCategoryActive => '使用中';

  @override
  String get searchErrorTitle => '検索結果を読み込めませんでした';

  @override
  String get healthLogsTitle => 'アプリ状態ログ';

  @override
  String get healthLogsLoadingTitle => 'ログを読み込み中';

  @override
  String get healthLogsLoadingMessage => '最近のアプリ状態ログを取得中…';

  @override
  String get healthLogsErrorTitle => 'ログを読み込めませんでした';

  @override
  String get healthLogsRetry => '再試行';

  @override
  String get healthLogsFilterAll => 'すべて';

  @override
  String get healthLogsFilterError => 'エラー';

  @override
  String get healthLogsFilterWarn => '警告';

  @override
  String get healthLogsFilterInfo => '情報';

  @override
  String get healthLogsCopy => 'コピー';

  @override
  String get healthLogsExport => '書き出し';

  @override
  String get healthLogsClear => '消去';

  @override
  String healthLogsShowingLatest(int count) {
    return '最新$count件を表示中';
  }

  @override
  String get healthLogsEmptyTitle => 'ログはまだありません';

  @override
  String get healthLogsEmptyMessage => 'アプリ状態ログがここに表示されます。';

  @override
  String get healthLogsEmptyFilterTitle => 'この条件に合うログはありません';

  @override
  String get healthLogsEmptyFilterMessage => '別の条件をお試しください。';

  @override
  String get healthLogsSnackCopied => 'コピーしました';

  @override
  String get healthLogsExportUnsupported => '書き出しはまだ対応していません';

  @override
  String healthLogsExportedTo(String path) {
    return '$pathに書き出しました';
  }

  @override
  String get healthLogsExportFailed => '書き出しに失敗しました';

  @override
  String get healthLogsClearDialogTitle => 'アプリ状態ログをすべて消去しますか？';

  @override
  String get healthLogsClearDialogBody => 'すべてのログを完全に削除します。';

  @override
  String get healthLogsDialogCancel => 'キャンセル';

  @override
  String get healthLogsDialogClear => '消去';

  @override
  String get healthLogsSnackCleared => 'ログを消去しました';

  @override
  String get calendarTitle => 'アーカイブ';

  @override
  String get calendarEmptyDay => 'この日の記録はありません。';

  @override
  String get calendarUnknownLabel => '不明';

  @override
  String calendarKcal(int calories) {
    return '${calories}kcal';
  }

  @override
  String monthlyTitle(int year, String month) {
    return '月次 • $year年$month月';
  }

  @override
  String get monthlyPrevTooltip => '前へ';

  @override
  String get monthlyNextTooltip => '次へ';

  @override
  String monthlyBestStreak(int count) {
    return '最長継続記録：$count';
  }

  @override
  String get monthlyWeekdayMon => '月';

  @override
  String get monthlyWeekdayTue => '火';

  @override
  String get monthlyWeekdayWed => '水';

  @override
  String get monthlyWeekdayThu => '木';

  @override
  String get monthlyWeekdayFri => '金';

  @override
  String get monthlyWeekdaySat => '土';

  @override
  String get monthlyWeekdaySun => '日';

  @override
  String monthlyDayDone(int done, int total) {
    return '完了：$done/$total';
  }

  @override
  String templatesMetaMarkerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '検査項目$_temp0件';
  }

  @override
  String templatesMetaMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String templatesMetaHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours',
      one: '$hours',
    );
    return '$_temp0時間';
  }

  @override
  String templatesMetaWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks',
      one: '$weeks',
    );
    return '$_temp0週間';
  }

  @override
  String templatesMetaDaysPerWeek(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '週$_temp0日';
  }

  @override
  String get templatesMetaFastCycle => '短期間のサイクル';

  @override
  String get templatesMetaSustainable => '無理なく続けられる';

  @override
  String get templatesMetaLowCarbGrams => '炭水化物100g未満';

  @override
  String get templatesMetaMinuteRange => '45〜60分';

  @override
  String get templatesMetaDaily => '毎日';

  @override
  String get templatesDomainBloodwork => '血液';

  @override
  String get templatesDomainBreathing => '呼吸';

  @override
  String get templatesDomainRoutine => 'ルーティン';

  @override
  String get templatesDomainDiet => '食事法';

  @override
  String get templatesDomainWorkout => 'トレーニング';

  @override
  String get templatesDomainSleep => '睡眠';

  @override
  String get templatesBreathingBoxTitle => 'ボックス呼吸';

  @override
  String get templatesBreathingBoxTagline => 'バランスと集中';

  @override
  String get templatesBreathing478Title => '4-7-8呼吸法';

  @override
  String get templatesBreathing478Tagline => '就寝前の落ち着きに';

  @override
  String get templatesBreathingCoherentTitle => 'コヒーレント呼吸';

  @override
  String get templatesBreathingCoherentTagline => '心拍変動';

  @override
  String get templatesBreathingTriangleTitle => '三角呼吸';

  @override
  String get templatesBreathingTriangleTagline => '簡単な始め方';

  @override
  String get templatesBreathingExtendedTitle => '長く息を吐く';

  @override
  String get templatesBreathingExtendedTagline => '副交感神経の活性化';

  @override
  String get templatesBreathingWimHofTitle => 'ウィム・ホフ';

  @override
  String get templatesBreathingWimHofTagline => '活力としなやかさ';

  @override
  String get templatesRoutineMorningTitle => '朝のルーティン';

  @override
  String get templatesRoutineMorningTagline => '理想的な一日の始まり';

  @override
  String get templatesRoutineEveningTitle => '夜のルーティン';

  @override
  String get templatesRoutineEveningTagline => '休息と準備';

  @override
  String get templatesRoutineDeepWorkTitle => '深い集中作業の時間';

  @override
  String get templatesRoutineDeepWorkTagline => '90分の集中セッション';

  @override
  String get templatesDietMediterraneanTitle => '地中海式食事法';

  @override
  String get templatesDietMediterraneanTagline => '長期的なバランス';

  @override
  String get templatesDietLowCarbTitle => '低炭水化物';

  @override
  String get templatesDietLowCarbTagline => '血糖の管理';

  @override
  String get templatesDietFasting168Title => '16/8間欠的断食';

  @override
  String get templatesDietFasting168Tagline => '代謝の柔軟性';

  @override
  String get templatesWorkoutPplTitle => 'プッシュ／プル／脚';

  @override
  String get templatesWorkoutPplTagline => '定番の筋肥大トレーニング';

  @override
  String get templatesWorkoutFullBodyTitle => '全身';

  @override
  String get templatesWorkoutFullBodyTagline => '初心者向け';

  @override
  String get templatesWorkoutZone2Title => 'ゾーン2有酸素運動';

  @override
  String get templatesWorkoutZone2Tagline => 'ミトコンドリアの能力';

  @override
  String get templatesSleepHygieneTitle => '睡眠衛生の手順';

  @override
  String get templatesSleepHygieneTagline => '体内時計のリセット';

  @override
  String get templatesSleepBlueLightTitle => 'ブルーライトを減らす';

  @override
  String get templatesSleepBlueLightTagline => 'メラトニンの保護';

  @override
  String get todayMoodTrendEmpty => '気分の記録がまだありません。今日の分から記録しましょう。';

  @override
  String get todayMoodSaveError => '保存できませんでした。もう一度お試しください。';

  @override
  String get todayMoodEmotionHappy => '幸せ';

  @override
  String get todayMoodEmotionPeaceful => '穏やか';

  @override
  String get todayMoodEmotionMotivated => '意欲的';

  @override
  String get todayMoodEmotionWorried => '心配';

  @override
  String get todayMoodEmotionStressed => 'ストレスを感じる';

  @override
  String get todayMoodEmotionTired => '疲れている';

  @override
  String get todayMoodEmotionSad => '悲しい';

  @override
  String get todayMoodEmotionAngry => '怒っている';

  @override
  String get todayMoodEmotionFocused => '集中している';

  @override
  String get todayMoodEmotionJoyful => 'うれしい';

  @override
  String get todayMoodEmotionGrateful => '感謝している';

  @override
  String get todayMoodEmotionAnxious => '不安';

  @override
  String get todayMoodTriggerWork => '仕事';

  @override
  String get todayMoodTriggerFamily => '家族';

  @override
  String get todayMoodTriggerHealth => '健康';

  @override
  String get todayMoodTriggerMoney => 'お金';

  @override
  String get todayMoodTriggerRelationship => '人間関係';

  @override
  String get todayMoodTriggerSleep => '睡眠';

  @override
  String get todayMoodTriggerOther => 'その他';

  @override
  String get lifeMeditationOutlineNote =>
      'これはプログラムの概要です。上のステップに自分のペースで取り組んでください。';

  @override
  String get financePortfolioEmptyTitle => '資産をまだ追加していません。';

  @override
  String get financePortfolioEmptyBody => '保有資産の現在価値を入力すると、純資産と資産配分がここに表示されます。';

  @override
  String get financePortfolioAddAssetButton => '資産を追加';

  @override
  String get financePortfolioFormAddTitle => '資産を追加';

  @override
  String get financePortfolioFormEditTitle => '資産を編集';

  @override
  String get financePortfolioFieldName => '資産名';

  @override
  String get financePortfolioFieldType => '種類（例：現金、金、ファンド）';

  @override
  String get financePortfolioFieldValue => '現在価値';

  @override
  String get financeFormSaveButton => '保存';

  @override
  String get financeFormDeleteButton => '削除';

  @override
  String get financeAssetTypeOther => 'その他';

  @override
  String get financeBudgetEmptyTitle => '予算をまだ追加していません。';

  @override
  String get financeBudgetEmptyBody =>
      'カテゴリごとに月間上限を設定しましょう。支出は実際の取引から自動計算されます。';

  @override
  String get financeBudgetAddButton => '予算を追加';

  @override
  String financeBudgetOfTotal(String total) {
    return '／予算$total';
  }

  @override
  String financeBudgetConsumedPct(int percent) {
    return '$percent%使用済み';
  }

  @override
  String get financeBudgetFormAddTitle => '予算を追加';

  @override
  String get financeBudgetFormEditTitle => '予算を編集';

  @override
  String get financeBudgetFieldCategory => 'カテゴリ';

  @override
  String get financeBudgetFieldLimit => '月間上限';

  @override
  String get financeGoalsEmptyTitle => '目標をまだ追加していません。';

  @override
  String get financeGoalsEmptyBody => '貯蓄目標を設定すると、進捗と達成時期の目安を確認できます。';

  @override
  String get financeGoalsAddButton => '目標を追加';

  @override
  String financeGoalsActiveAverage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '取り組み中の目標$_temp0件 · 平均';
  }

  @override
  String get financeGoalsEtaCompleted => '完了';

  @override
  String financeGoalsEtaMonths(int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months',
      one: '$months',
    );
    return '約$_temp0か月 · $amount／月';
  }

  @override
  String get financeGoalsEtaNoContribution => '毎月の積立額が未設定';

  @override
  String get financeGoalsFormAddTitle => '目標を追加';

  @override
  String get financeGoalsFormEditTitle => '目標を編集';

  @override
  String get financeGoalsFieldName => '目標名';

  @override
  String get financeGoalsFieldTarget => '目標額';

  @override
  String get financeGoalsFieldCurrent => '現在の金額';

  @override
  String get financeGoalsFieldMonthly => '毎月の積立額';

  @override
  String get financeSubsEmptyTitle => 'サブスクリプションをまだ追加していません。';

  @override
  String get financeSubsEmptyBody => '利用中のサブスクリプションを追加して、月々の合計費用を一か所で確認しましょう。';

  @override
  String get financeSubsAddSubscriptionButton => 'サブスクリプションを追加';

  @override
  String financeSubsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '利用中のサブスクリプション$_temp0件';
  }

  @override
  String get financeSubsPerMonth => '／月';

  @override
  String get financeSubsPerYear => '／年';

  @override
  String get financeSubsFormAddTitle => 'サブスクリプションを追加';

  @override
  String get financeSubsFormEditTitle => 'サブスクリプションを編集';

  @override
  String get financeSubsFieldName => '名前';

  @override
  String get financeSubsFieldAmount => '金額';

  @override
  String get financeSubsFieldCategory => 'カテゴリ（例：娯楽）';

  @override
  String get financeSubsPeriodMonthly => '月払い';

  @override
  String get financeSubsPeriodYearly => '年払い';

  @override
  String get diagnosticsTopBarLabel => '設定 · 診断情報';

  @override
  String get diagnosticsTitle => '診断情報';

  @override
  String get diagnosticsIntro => 'このファイルには技術情報と最近のログが含まれ、問題解決に使われます。';

  @override
  String get diagnosticsGenerating => '生成中…';

  @override
  String get diagnosticsGenerateExport => '生成して書き出し';

  @override
  String get diagnosticsExportFailed => '書き出しに失敗しました';

  @override
  String get diagnosticsExportSuccess => '診断情報を書き出しました';

  @override
  String get diagnosticsLastGenerated => '最終生成日時';

  @override
  String get diagnosticsCopyPath => 'パスをコピー';

  @override
  String get diagnosticsPathCopied => 'パスをコピーしました';

  @override
  String get aiJournalTitle => 'クイック入力';

  @override
  String get aiJournalInstruction => '今日したことを教えてください。代わりに記録します。';

  @override
  String get aiJournalHint => '例：「45分運動し、チキンサラダを約500カロリー食べ、水を2L飲み、数学を30分勉強した」';

  @override
  String get aiJournalSubmitButton => '分析して記録';

  @override
  String get aiJournalStatusAnalyzing => '分析中…';

  @override
  String get aiJournalStatusApplying => '適用中…';

  @override
  String get aiJournalStatusCancelled => 'キャンセルしました。';

  @override
  String get aiJournalNothingApplied =>
      '保存できませんでした。入力したテキストは残っています。再試行するか、手動で記録してください。';

  @override
  String aiJournalStatusApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0件の操作を適用しました';
  }

  @override
  String get aiJournalCloudDisabled => 'AIは無効です。テキストは保持され、手動入力は引き続き利用できます。';

  @override
  String get healthNoTrainingYet =>
      'トレーニングの記録はまだありません。追加ボタンから最初のセッションを記録しましょう。';

  @override
  String get healthNoBodyDataYet => '体組成のデータはまだありません。';

  @override
  String get healthNoNutritionYet => '栄養の記録はまだありません。追加ボタンから最初の食事を記録しましょう。';

  @override
  String get healthNoMealsLogged => '今日の食事の記録はありません。';

  @override
  String get healthBiologyTopBarLabel => '健康 · 身体';

  @override
  String get healthNoVitalsYet => 'バイタルの測定はまだありません。追加ボタンから最初の値を記録しましょう。';

  @override
  String get healthNoBloodPanelYet => '血液検査はまだ記録されていません。';

  @override
  String get healthNoNutrientPanelYet => '栄養素の検査はまだ記録されていません。';

  @override
  String get healthSupplementStackTitle => '今日のサプリメント';

  @override
  String get archivedCatsTitle => 'アーカイブしたカテゴリ';

  @override
  String get archivedCatsEmptyTitle => 'アーカイブした項目はありません';

  @override
  String get archivedCatsEmptyMessage => 'カテゴリをアーカイブすると、ここに表示されます。';

  @override
  String get archivedCatsErrorTitle => 'アーカイブしたカテゴリを読み込めませんでした';

  @override
  String get archivedCatsErrorMessage => 'もう一度お試しください。';

  @override
  String archivedCatsUnitLabel(String unit) {
    return '単位：$unit';
  }

  @override
  String get archivedCatsUnarchiveTooltip => 'アーカイブ解除';

  @override
  String get archivedCatsUnarchivedSnack => 'カテゴリのアーカイブを解除しました';

  @override
  String get archivedCatsActionFailedSnack => '操作に失敗しました';

  @override
  String get archivedCatsTypeBoolean => 'はい/いいえ';

  @override
  String get archivedCatsTypeText => 'テキスト';

  @override
  String get archivedCatsTypeScale => '尺度';

  @override
  String get archivedCatsTypeNumeric => '数値';

  @override
  String get sysRecoverySecurityWarning => 'セキュリティ警告';

  @override
  String get sysRecoveryDbFailed => 'データベースを開けませんでした。';

  @override
  String get sysRecoveryKeyAccessUnavailable =>
      '現在、データのセキュリティキーにアクセスできません。安全な保存領域が利用できる状態で再試行するか、サポートにお問い合わせください。端末内データをリセットしても、キーへのアクセスは復旧しません。';

  @override
  String get sysRecoveryTemporaryFault =>
      'データはまだこの端末にあります。空き容量を増やすか、しばらく待ってから再試行してください。問題が続く場合は、サポートにお問い合わせください。';

  @override
  String get sysRecoveryResetUnfinished =>
      'リセットは完了していません。一部のデータはすでに削除されている可能性があります。続行すると残りも削除されます。';

  @override
  String get sysRecoveryFaultPersists =>
      'アプリを何度起動してもデータを開けませんでした。データはまだこの端末にあります。まず端末を再起動し、アプリを更新してから再試行してください。解決しない場合は、サポートに問い合わせるか、リセットして最初から始めてください。';

  @override
  String sysRecoveryKeyMissingBody(String feature) {
    return 'データはまだこの端末にありますが、端末のバックアップや機種の切り替えの際に、セキュリティキーが一緒に引き継がれませんでした。\n\n古い端末でアプリを更新し、設定の「$feature」で移行ファイルを作成してください。または、暗号化されたコンピューターのバックアップからこの端末を設定し直してください。\n\n古い端末をお持ちでない場合、このデータは開けません。リセットして最初からやり直せます。';
  }

  @override
  String sysRecoveryKeyMissingBodyAndroid(String feature) {
    return 'データはまだこの端末にありますが、端末のバックアップや機種の切り替えの際に、セキュリティキーが一緒に引き継がれませんでした。\n\n古い端末でアプリを更新し、設定の「$feature」で移行ファイルを作成してください。\n\n古い端末をお持ちでない場合、このデータは開けません。リセットして最初からやり直せます。';
  }

  @override
  String get sysRecoveryKeyMissingResetNote =>
      'リセットすると、このスマートフォン内のデータは完全に削除され、元に戻せません。';

  @override
  String get sysRecoveryRetry => '再試行';

  @override
  String get sysRecoveryResetLocalDestructive => '端末内データをリセット（データを削除）';

  @override
  String get sysRecoveryResetTitle => '端末内のすべてのデータをリセットしますか？';

  @override
  String get sysRecoveryResetWarning => '端末内の健康、家計、個人データをすべて完全に削除します。';

  @override
  String get sysRecoveryResetIrreversible => 'この操作は取り消せません。';

  @override
  String get sysRecoveryCancel => 'キャンセル';

  @override
  String get sysRecoveryResetEverything => 'すべてをリセット';

  @override
  String get sysRecoveryConfirmTitle => 'リセットを確認';

  @override
  String sysRecoveryTypeToConfirm(String token) {
    return '確認のため「$token」と入力してください。';
  }

  @override
  String get sysRecoveryConfirm => '確認';

  @override
  String get safeRecoveryCriticalError => '重大なエラー';

  @override
  String get safeRecoveryHeadline => '問題が発生しました。';

  @override
  String get safeRecoveryQuote => '「LifeOSを安全に続行できません。アプリの再起動をお試しください。」';

  @override
  String get safeRecoveryRestart => 'アプリを再起動';

  @override
  String get safeRecoveryResetLocal => '端末内データをリセット';

  @override
  String get safeRecoveryResetDialogTitle => 'データをリセットしますか？';

  @override
  String get safeRecoveryResetDialogBody => '端末内のすべてのデータが削除されます。この操作は取り消せません。';

  @override
  String get safeRecoveryResetDialogCancel => 'キャンセル';

  @override
  String get safeRecoveryResetDialogConfirm => 'リセット';

  @override
  String get backFabLabel => '戻る';

  @override
  String get dosedTagAdd => '追加';

  @override
  String get aiConfirmReviewTitle => 'AIの結果を確認';

  @override
  String get aiConfirmActionsTitle => '操作を確認';

  @override
  String aiConfirmConfidence(int percent) {
    return '信頼度：$percent%';
  }

  @override
  String get aiConfirmCancel => 'キャンセル';

  @override
  String aiConfirmApplyActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '操作$count件を適用',
      one: '操作$count件を適用',
      zero: '操作を適用',
    );
    return '$_temp0';
  }

  @override
  String get lifeGoalActiveGoalsEmpty => '取り組み中の目標はまだありません。上から最初の目標を作成してください。';

  @override
  String get educationPomodoroFocusTip =>
      '集中する時間を守りましょう。このセッションでは最も難しい課題に取り組み、気が散ることは後回しにしましょう。';

  @override
  String get educationPomodoroFocusLabel => '集中セッション';

  @override
  String get educationPomodoroBreakLabel => '休憩';

  @override
  String get educationPomodoroSessionsEmpty => '今日の学習記録はありません。';

  @override
  String get educationPomodoroCourseLabel => '科目';

  @override
  String get educationPomodoroCoursePick => '科目を選択';

  @override
  String get educationPomodoroNoCourses => '先に科目を追加すると、集中時間が保存され、分析に反映されます。';

  @override
  String get educationPomodoroAddCourse => '科目を追加';

  @override
  String educationPomodoroUnsavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完了した集中時間枠$count件を保存できませんでした。',
      one: '完了した集中時間枠1件を保存できませんでした。',
    );
    return '$_temp0';
  }

  @override
  String get educationPomodoroSavedToday => '今日保存した記録';

  @override
  String get educationPomodoroStatusDone => '完了';

  @override
  String educationPomodoroDurationMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String educationPomodoroDurationHoursMinutes(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String get stressLevelOptimal => '最適 — 準備良好';

  @override
  String get stressLevelLow => 'ストレスが低い';

  @override
  String get stressLevelModerate => '中程度の負荷';

  @override
  String get stressLevelHigh => '負担が大きい';

  @override
  String get stressLevelOverreached => '負荷過多';

  @override
  String get stressFactorHrv => 'HRV（RMSSD）';

  @override
  String get stressFactorRestingHr => '安静時心拍数';

  @override
  String get stressFactorSleepDebt => '睡眠負債';

  @override
  String get stressFactorTrainingLoad => 'トレーニング負荷';

  @override
  String get stressFactorNasaTlx => '主観評価（NASA-TLX）';

  @override
  String get recoveryLevelReady => '準備完了';

  @override
  String get recoveryLevelModerate => '中程度';

  @override
  String get recoveryLevelFatigued => '疲労';

  @override
  String get recoveryLevelRest => '休息';

  @override
  String get recoveryRecHrvBelowBaseline => 'HRVが基準値を下回っています。軽めの一日を検討しましょう';

  @override
  String get recoveryRecHrvSuppressed => 'HRVが大きく低下しています。休息を優先しましょう';

  @override
  String recoveryRecRestingHrElevated(int bpm) {
    return '安静時心拍数が${bpm}bpm上昇しています';
  }

  @override
  String recoveryRecLowSleep(String hours) {
    return '昨夜の睡眠は$hours時間だけでした';
  }

  @override
  String recoveryRecSleepDebt(String hours) {
    return '睡眠負債が$hours時間たまっています';
  }

  @override
  String get recoveryRecHighTrainingLoad => '最近のトレーニング負荷が高めです。回復状態を確認しましょう';

  @override
  String get recoveryRecGood => '回復状態は良好で、トレーニングの準備ができているようです';

  @override
  String get financeTodayNoTransactions => '今日の取引はありません。';

  @override
  String get categoriesHeading => 'カテゴリ';

  @override
  String get brainMoodSaveFailed => '保存できませんでした。もう一度お試しください。';

  @override
  String get brainMoodScaleVeryBad => 'とても悪い';

  @override
  String get brainMoodScaleBad => '悪い';

  @override
  String get brainMoodScaleOkay => 'ふつう';

  @override
  String get brainMoodScaleGood => '良い';

  @override
  String get brainMoodScaleVeryGood => 'とても良い';

  @override
  String get brainEnergyScaleVeryLow => 'とても低い';

  @override
  String get brainEnergyScaleLow => '低い';

  @override
  String get brainEnergyScaleMedium => '中程度';

  @override
  String get brainEnergyScaleHigh => '高い';

  @override
  String get brainEnergyScaleVeryHigh => 'とても高い';

  @override
  String get brainCycleSaveFailed => '保存できませんでした。もう一度お試しください。';

  @override
  String get brainCyclePhaseBlurbMenstrual => '周期の始まりです。自分にゆとりを持たせましょう。';

  @override
  String get brainCyclePhaseBlurbFollicular => '活力が上がる時期です。新しいことを始めるのに向いています。';

  @override
  String get brainCyclePhaseBlurbOvulation => '活力が最も高まる時期です。';

  @override
  String get brainCyclePhaseBlurbLuteal => 'ペースが落ち着く時期です。休息を優先しましょう。';

  @override
  String get brainCyclePhaseMenstrual => '月経期';

  @override
  String get brainCyclePhaseFollicular => '卵胞期';

  @override
  String get brainCyclePhaseOvulation => '排卵期';

  @override
  String get brainCyclePhaseLuteal => '黄体期';

  @override
  String get onboardingRecoAddFailed => '追加できませんでした。もう一度お試しください。';

  @override
  String onboardingRecoAddedWithProgram(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ ルーティン$_temp0件とプログラム1件を追加しました';
  }

  @override
  String onboardingRecoAddedRoutinesOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '✓ ルーティン$_temp0件を追加しました';
  }

  @override
  String get onboardingRecoProgramSleepReset7 => '7日間の睡眠リセット';

  @override
  String get onboardingRecoProgramMorningReset21 => '21日間の朝のリセット';

  @override
  String get onboardingRecoProgramHabit66 => '66日間の新しい習慣';

  @override
  String get todayHydrationAddButton => '追加';

  @override
  String get healthInsightSleepDebtTitle => '蓄積した睡眠負債';

  @override
  String healthInsightSleepDebtReason(String hours) {
    return '過去一週間に$hours時間の睡眠負債が見られます。AASMは一晩7時間以上を推奨しています。';
  }

  @override
  String get healthInsightSleepDebtStep1 => 'これから数晩は、睡眠を30〜60分増やすことを目指しましょう';

  @override
  String get healthInsightSleepDebtStep2 => '一定の睡眠スケジュールを保ちましょう';

  @override
  String get healthInsightSleepDebtStep3 => '就寝前の1時間は画面を見る時間を控えましょう';

  @override
  String get healthInsightLoadSpikeTitle => 'トレーニング負荷の急増';

  @override
  String healthInsightLoadSpikeReason(int percent) {
    return '週間トレーニング負荷が先週より$percent%増加しました。急な負荷の増加は、けがのリスクを高める可能性があります。';
  }

  @override
  String get healthInsightLoadSpikeStep1 => '軽めのセッションや、軽い運動で回復を促す日を検討しましょう';

  @override
  String get healthInsightLoadSpikeStep2 => '普段と違う疲労や関節の違和感に注意しましょう';

  @override
  String get healthInsightLoadSpikeStep3 => 'トレーニング負荷は週10〜15%ずつ、徐々に増やしましょう';

  @override
  String get healthInsightStressHighTitle => 'ストレスの高まりを検出';

  @override
  String healthInsightStressHighReason(int score) {
    return 'ストレススコアは$score/100です。';
  }

  @override
  String get healthInsightStressHighStep1 => '5分間の呼吸エクササイズを試しましょう';

  @override
  String get healthInsightStressHighStep2 => '可能なら屋外を少し歩きましょう';

  @override
  String get healthInsightStressHighStep3 => '気づきを得るため、ストレスの原因を記録することも検討しましょう';

  @override
  String get healthInsightNutritionTitle => '栄養が目標から外れています';

  @override
  String healthInsightNutritionReason(int score) {
    return '栄養目標の達成スコアは$score/100です。';
  }

  @override
  String get healthInsightNutritionStep1 => 'カロリーと三大栄養素の目標を見直しましょう';

  @override
  String get healthInsightNutritionStep2 => '次の2〜3日分の食事を先に計画しましょう';

  @override
  String get healthInsightNutritionStep3 => '記録が難しい場合は、まずたんぱく質の摂取に注目しましょう';

  @override
  String get healthInsightCardioTitle => '心血管・代謝の指標';

  @override
  String get healthInsightCardioReason => '一部の心血管・代謝の指標が正常範囲外です。';

  @override
  String healthInsightCardioReasonBloodPressure(
    String systolic,
    String diastolic,
  ) {
    return '平均血圧（$systolic/$diastolic mmHg）が正常範囲外です。';
  }

  @override
  String healthInsightCardioReasonHba1c(String value) {
    return 'HbA1c（$value）が正常範囲外です。';
  }

  @override
  String healthInsightCardioReasonBoth(
    String systolic,
    String diastolic,
    String hba1c,
  ) {
    return '平均血圧（$systolic/$diastolic mmHg）とHbA1c（$hba1c）が正常範囲外です。';
  }

  @override
  String get healthInsightCardioStep1 => 'この推移について医療従事者に相談しましょう';

  @override
  String get healthInsightCardioStep2 => '定期的な確認を続けましょう';

  @override
  String get healthInsightCardioDisclaimer =>
      'これは医療上の診断ではありません。臨床的な解釈は医療専門家にご相談ください。';

  @override
  String get healthInsightSystemStrainTitleHigh => '全身の負担が高い';

  @override
  String get healthInsightSystemStrainTitleElevated => '全身の負担が上昇';

  @override
  String healthInsightSystemStrainReason(int score, String factor) {
    return '総合負担スコア：$score/100。$factor';
  }

  @override
  String get healthInsightSystemStrainFallbackFactor => '複数のストレスの兆候が見られます。';

  @override
  String get healthInsightSystemStrainStep1 => '今夜は8時間以上の睡眠を優先しましょう';

  @override
  String get healthInsightSystemStrainStep2 => '休養日や、軽い運動で回復を促す日を検討しましょう';

  @override
  String get healthInsightSystemStrainStep3 => 'カフェインや刺激物の摂取を減らしましょう';

  @override
  String get healthInsightAutonomicTitle => '交感神経の活動が上昇';

  @override
  String get healthInsightAutonomicStep1 => '深呼吸やボックス呼吸（4-7-8のパターン）を試しましょう';

  @override
  String get healthInsightAutonomicStep2 => '一時的に高強度のトレーニングを控えましょう';

  @override
  String get healthInsightAutonomicStep3 => '自然の中の散歩や瞑想など、副交感神経の働きを意識しましょう';

  @override
  String get healthInsightCardioRiskTitle => '心血管・代謝リスクが上昇';

  @override
  String healthInsightCardioRiskReason(int score, String factor) {
    return 'リスクスコア：$score/100。$factor';
  }

  @override
  String get healthInsightCardioRiskFallbackFactor => '複数のリスク要因が見られます。';

  @override
  String get healthInsightCardioRiskStep1 => 'リスクの状況を医療従事者に相談しましょう';

  @override
  String get healthInsightCardioRiskStep2 => '運動、食事、ストレス管理など、変えられる要因に取り組みましょう';

  @override
  String get healthInsightCrpSpikeTitle => '炎症指標の急上昇を検出';

  @override
  String get healthInsightCrpSpikeStep1 => '症状を確認し、体調不良があれば記録しましょう';

  @override
  String get healthInsightCrpSpikeStep2 => '十分な休息と回復を確保しましょう';

  @override
  String get healthInsightCrpSpikeStep3 => '2〜4週間後のCRP再検査を検討しましょう';

  @override
  String healthInsightScreeningOverdueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '時期を迎えた検診$count件',
      one: '時期を迎えた検診1件',
    );
    return '$_temp0';
  }

  @override
  String healthInsightScreeningOverdueReason(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '予約時期を迎えている可能性がある予防検診が$count件あります。',
      one: '予約時期を迎えている可能性がある予防検診が1件あります。',
    );
    return '$_temp0';
  }

  @override
  String get healthInsightScreeningOverdueStep1 => '健康のタイムラインで検診の予定を確認しましょう';

  @override
  String get healthInsightScreeningOverdueStep2 => '時期を過ぎた検診は医療機関で予約しましょう';

  @override
  String get healthInsightScreeningOverdueDisclaimer =>
      '一般的な健康意識向上のためのリマインダーです。実際の検診日程は医療従事者が判断します。';

  @override
  String healthInsightDimensionScoreReason(int score) {
    return 'スコア：$score/100。';
  }

  @override
  String get healthInsightFitnessLowTitle => '体力に注意が必要です';

  @override
  String get healthInsightFitnessModerateTitle => '体力は改善の余地があります';

  @override
  String get healthInsightStrengthLowTitle => '筋力に注意が必要です';

  @override
  String get healthInsightStrengthModerateTitle => '筋力は改善の余地があります';

  @override
  String get healthInsightSleepLowTitle => '睡眠に注意が必要です';

  @override
  String get healthInsightSleepModerateTitle => '睡眠は改善の余地があります';

  @override
  String get healthInsightNutritionLowTitle => '栄養に注意が必要です';

  @override
  String get healthInsightNutritionModerateTitle => '栄養は改善の余地があります';

  @override
  String get healthInsightStressLowTitle => 'ストレスに注意が必要です';

  @override
  String get healthInsightStressModerateTitle => 'ストレスは改善の余地があります';

  @override
  String get healthInsightCardiometabolicLowTitle => '心血管・代謝に注意が必要です';

  @override
  String get healthInsightCardiometabolicModerateTitle => '心血管・代謝は改善の余地があります';

  @override
  String get healthInsightFitnessActionStep1 => '週150分以上の中程度の運動を目指しましょう（WHO）';

  @override
  String get healthInsightFitnessActionStep2 => '10分の散歩から始め、少しずつ増やしましょう';

  @override
  String get healthInsightStrengthActionStep1 => '週2日以上の筋力トレーニングを目指しましょう（WHO）';

  @override
  String get healthInsightStrengthActionStep2 => '大きな筋群を使う複合的な動きに取り組みましょう';

  @override
  String get healthInsightSleepActionStep1 => '一晩7時間以上の睡眠を目指しましょう（AASM）';

  @override
  String get healthInsightSleepActionStep2 => '一定の睡眠スケジュールを保ちましょう';

  @override
  String get healthInsightNutritionActionStep1 => '食事を継続的に記録し、把握しやすくしましょう';

  @override
  String get healthInsightNutritionActionStep2 => 'まず、たんぱく質の目標達成を重視しましょう';

  @override
  String get healthInsightStressActionStep1 => '最近のストレス記録を確認しましょう';

  @override
  String get healthInsightStressActionStep2 => '毎日5分、呼吸法や瞑想を試しましょう';

  @override
  String get healthInsightCardiometabolicActionStep1 => '定期的な確認を続けましょう';

  @override
  String get healthInsightCardiometabolicActionStep2 => '解釈は医療従事者に相談しましょう';

  @override
  String get screeningAnnualCheckupTitle => '年に一度の健康診断';

  @override
  String get screeningAnnualCheckupRationale => 'すべての成人に、年に一度の受診が推奨されます。';

  @override
  String get screeningBloodPanelTitle => '年に一度の血液検査';

  @override
  String get screeningBloodPanelRationale => '基準値の把握のため、年に一度の総合的な血液検査。';

  @override
  String get screeningDentalTitle => '歯科検診';

  @override
  String get screeningDentalRationale => '口腔の健康のため、6か月ごとの受診が推奨されます。';

  @override
  String get screeningEyeExamTitle => '眼科検診';

  @override
  String get screeningEyeExamRationale => '1〜2年ごとの眼科検診が推奨されます。';

  @override
  String get screeningEyeExamRationaleSenior => '60歳以上の成人には、年に一度の眼科検診が推奨されます。';

  @override
  String get screeningBloodPressureTitle => '血圧測定';

  @override
  String get screeningBloodPressureRationale => 'すべての成人に、定期的な血圧測定が推奨されます。';

  @override
  String get screeningLipidPanelTitle => '脂質検査';

  @override
  String get screeningLipidPanelRationale => '40歳未満の成人には、4〜6年ごとの脂質検査が推奨されます。';

  @override
  String get screeningLipidPanelRationaleSenior =>
      '40歳以上の成人には、年に一度の脂質検査が推奨されます。';

  @override
  String get screeningDiabetesTitle => '糖尿病検診（HbA1c・空腹時血糖）';

  @override
  String get screeningDiabetesRationale => '35歳以上の成人には、3年ごとの糖尿病検診が推奨されます。';

  @override
  String get screeningColonTitle => '大腸がん検診';

  @override
  String get screeningColonRationale => '45歳からの大腸がん検診が推奨されます。';

  @override
  String get screeningSkinTitle => '皮膚がん検診';

  @override
  String get screeningSkinRationale => '年に一度の皮膚の診察が推奨されます。';

  @override
  String get healthAnalyticsEmpty =>
      '分析に必要な健康データがまだ不足しています。活動、睡眠、栄養を記録すると、個人に合った分析がここに表示されます。';

  @override
  String get genericError => '問題が発生しました。もう一度お試しください。';

  @override
  String get paywallUpgradeCta => 'アップグレード';

  @override
  String paywallFeaturePremiumLabel(String label) {
    return '$label · Premium';
  }

  @override
  String get paywallLabelMonthlySummary => '月間のまとめ';

  @override
  String get paywallLabelHealthAnalytics => '健康の分析';

  @override
  String get paywallLabelEducationAnalytics => '学習の分析';

  @override
  String get appShellOfflineBanner => 'オフライン — 変更は端末内に保存されています';

  @override
  String get paywallLabelAiJournal => 'AI日記';

  @override
  String get lifeJournalSaveFailed => '保存できませんでした。テキストは入力欄に残っています。再試行してください。';

  @override
  String get paywallLabelTrackers => '測定';

  @override
  String get paywallLabelCrossDomain => '分野横断の分析';

  @override
  String get paywallLabelZReport => 'Z-Report';

  @override
  String unitMinutesShort(String value) {
    return '$value分';
  }

  @override
  String get unitHourShort => '時間';

  @override
  String unitMinutesRange(String logged, String target) {
    return '$logged／$target分';
  }

  @override
  String unitDaysShort(String value) {
    return '$value日';
  }

  @override
  String unitHoursMinutesShort(String hours, String minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String get routineTypeAvoidLabel => '控える';

  @override
  String get bloodCategoryHematology => '血液学';

  @override
  String get bloodCategoryMetabolic => '代謝';

  @override
  String get bloodCategoryLipid => '脂質';

  @override
  String get bloodCategoryLiver => '肝臓';

  @override
  String get bloodCategoryKidney => '腎臓';

  @override
  String get bloodCategoryThyroid => '甲状腺';

  @override
  String get bloodCategoryHormone => 'ホルモン';

  @override
  String get bloodCategoryVitamin => 'ビタミン';

  @override
  String get bloodCategoryMineral => 'ミネラル';

  @override
  String get bloodCategoryInflammation => '炎症';

  @override
  String get bloodCategoryCardiac => '心臓';

  @override
  String get meditationLevelBeginner => '初心者';

  @override
  String get meditationLevelIntermediate => '中級';

  @override
  String get meditationLevelAdvanced => '上級';

  @override
  String get meditationProg1Title => '7日間のマインドフルネス';

  @override
  String get meditationProg1Style => 'マインドフルネス';

  @override
  String get meditationProg1Duration => '7日間 × 10分';

  @override
  String get meditationProg1Desc => '呼吸に意識を戻す、ボディスキャン、今この瞬間に気づく練習。';

  @override
  String get meditationProg1S1 => '1日目 — 呼吸に意識を向ける（10分）';

  @override
  String get meditationProg1S2 => '2日目 — ボディスキャン（10分）';

  @override
  String get meditationProg1S3 => '3日目 — 思考を観察する（12分）';

  @override
  String get meditationProg1S4 => '4日目 — 音に気づく（10分）';

  @override
  String get meditationProg1S5 => '5日目 — 歩く瞑想（15分）';

  @override
  String get meditationProg1S6 => '6日目 — 開かれた気づき（15分）';

  @override
  String get meditationProg1S7 => '7日目 — 感謝と意図（12分）';

  @override
  String get meditationProg2Title => 'メッタ（慈悲の瞑想）';

  @override
  String get meditationProg2Style => '慈悲の瞑想';

  @override
  String get meditationProg2Duration => '14日間 × 12分';

  @override
  String get meditationProg2Desc => 'まず自分に、次に大切な人に、そしてすべての人に思いやりを向けます。';

  @override
  String get meditationProg2S1 => '1週目 — 自分への思いやり';

  @override
  String get meditationProg2S2 => '2週目 — 大切な人、知らない人、そしてすべての人へ';

  @override
  String get meditationProg3Title => '呼吸法プログラム';

  @override
  String get meditationProg3Style => 'プラーナーヤーマ';

  @override
  String get meditationProg3Duration => '21日間 × 15分';

  @override
  String get meditationProg3Desc => '4-7-8、ボックス呼吸、片鼻呼吸の技法。';

  @override
  String get meditationProg3S1 => '1週目 — 4-7-8呼吸法';

  @override
  String get meditationProg3S2 => '2週目 — ボックス呼吸（4-4-4-4）';

  @override
  String get meditationProg3S3 => '3週目 — ナディ・ショーダナ（片鼻呼吸）';

  @override
  String get meditationProg4Title => '睡眠のための瞑想';

  @override
  String get meditationProg4Style => 'ヨガニドラ';

  @override
  String get meditationProg4Duration => '自由な日程 × 20分';

  @override
  String get meditationProg4Desc => 'ベッドで全身を緩め、眠りへと向かいます。';

  @override
  String get meditationProg4S1 => 'ボディスキャン（20分）';

  @override
  String get meditationProg4S2 => 'ヨガニドラの意識の巡回（20分）';

  @override
  String get meditationProg4S3 => '数を数える＋呼吸（15分）';

  @override
  String get meditationProg5Title => '集中力づくり';

  @override
  String get meditationProg5Style => '集中';

  @override
  String get meditationProg5Duration => '30日間 × 12分';

  @override
  String get meditationProg5Desc => '一つの対象への集中と、注意を持続する練習。';

  @override
  String get meditationProg5S1 => '1週目 — ろうそくの炎を見つめる';

  @override
  String get meditationProg5S2 => '2週目 — マントラの反復';

  @override
  String get meditationProg5S3 => '3週目 — 数を数える（1〜10）';

  @override
  String get meditationProg5S4 => '4週目 — 開かれた注意';

  @override
  String get meditationProg6Title => 'ヴィパッサナー（洞察の瞑想）';

  @override
  String get meditationProg6Style => '洞察';

  @override
  String get meditationProg6Duration => '60日間 × 30分';

  @override
  String get meditationProg6Desc => '思考や感情が変化していく性質を観察します。';

  @override
  String get meditationProg6S1 => '1か月目 — アーナーパーナ（呼吸への気づき）';

  @override
  String get meditationProg6S2 => '2か月目 — ヴィパッサナー（身体感覚）';

  @override
  String legalLastUpdated(String date) {
    return '最終更新日：$date';
  }

  @override
  String get legalPrivacyTitle => 'プライバシーポリシー';

  @override
  String get legalPrivacyUpdatedDate => '2026年12月30日';

  @override
  String get legalPrivacyContact =>
      'データの削除、ポータビリティ、処理への異議申し立ては、support@yulalab.comまでご連絡ください。GDPR／KVKKに基づき、30日以内に回答します。';

  @override
  String get legalPrivacyS1Heading => '1. 収集するデータ';

  @override
  String get legalPrivacyS1P1 =>
      'LifeOSは主に、健康、家計、学習、暮らしのデータを端末内で処理します。アカウントを作成すると、メールアドレスと認証記録がSupabaseに保存されます。また、インストール環境や同期の競合を区別するため、無作為に生成した端末識別子を使います。';

  @override
  String get legalPrivacyS1P2 => '収集される可能性のあるデータ：';

  @override
  String get legalPrivacyS1P3 => '• アカウント：メールアドレス、ハッシュ化されたパスワード';

  @override
  String get legalPrivacyS1P4 =>
      '• 健康：ご自身で入力した睡眠、運動、栄養、薬、バイタルの記録。許可された場合、LifeOSはAppleヘルスケア／Health Connectから歩数、睡眠、運動のデータのみを読み取ります。月経日のデータは、周期の記録で別に許可した場合にのみ読み取ります。LifeOSはこれらのアプリに何も書き込みません。';

  @override
  String get legalPrivacyS1P5 => '• 家計：取引、予算、目標、サブスクリプションの記録';

  @override
  String get legalPrivacyS1P6 => '• 暮らし：習慣、日記、感謝、ビジョン';

  @override
  String get legalPrivacyS1P7 =>
      '• 診断情報：Sentryのエラーレポートは、クラッシュレポートを明示的に有効にした場合のみ送信されます。送信前にユーザーとメールアドレスの項目は削除されますが、端末、OS、エラーに関する技術情報は残る場合があります。';

  @override
  String get legalPrivacyS1P8 =>
      '• AI：オンラインでのテキスト処理には、リクエストごとに個別の承認が必要です。承認画面には、選択したテキスト、必要な端末上の基準日、提供元、モデルが表示されます。クラウド同期への同意は、AIへの共有を許可するものではありません。';

  @override
  String get legalPrivacyS1P9 => '• 技術的識別情報：無作為に生成した端末識別子、アプリのバージョン、同期状態の情報';

  @override
  String get legalPrivacyS2Heading => '2. データの保存';

  @override
  String get legalPrivacyS2P1 =>
      'LifeOSは端末内のアプリ領域に記録を保存します。保護の方法はプラットフォームと保存方式によって異なり、現在の保存状態はBrain設定に表示されます。任意のクラウド同期は、有効にするまでオフです。';

  @override
  String get legalPrivacyS2P2 =>
      'クラウド同期を明示的に有効にすると、対応するトラッカーの内容、端末識別子、タイムスタンプがSupabaseに送信されます。アカウントの識別と行レベルセキュリティによりアクセスを制限しますが、オンラインシステムにおけるアクセスや可用性の絶対的な保証は行いません。';

  @override
  String get legalPrivacyS3Heading => '3. 第三者サービス';

  @override
  String get legalPrivacyS3P1 =>
      '• Supabase（アカウントと任意の同期）：メールアドレスと認証記録に加え、同期を有効にした場合は対応するトラッカーの内容と技術的な同期項目を処理します。';

  @override
  String get legalPrivacyS3P2 =>
      '• オンラインAIは任意であり、リクエストごとに送信するテキストへの個別承認が必要です。手動の記録はAIなしで利用できます。';

  @override
  String get legalPrivacyS3P3 =>
      '• Sentry（任意の診断情報）：クラッシュレポートを明示的に有効にした場合のみ、エラーとパフォーマンスのイベントが送信される場合があります。自動セッション追跡はオフです。ユーザーとメールアドレスの項目は削除されますが、技術情報は残る場合があります。';

  @override
  String get legalPrivacyS3P4 =>
      '• Apple App Store／Google Play Billing：サブスクリプションの管理。';

  @override
  String get legalPrivacyS3P5 =>
      '• Appleヘルスケア／Health Connect：許可された場合にのみ読み取ります。';

  @override
  String get legalPrivacyS4Heading => '4. AIによるデータの利用';

  @override
  String get legalPrivacyS4P1 =>
      'オンラインAIが利用可能な場合、承認したテキストは認証済みのLifeOSゲートウェイを経由して、承認画面で指定された提供元に送られます。送られるのは選択したテキストと必要な基準日だけで、保存済み記録、音声、写真が自動添付されることはありません。アクセスと利用の管理のため、リクエスト識別子、アカウント・セッション識別子、利用枠のタイムスタンプ、トークン・費用のカウンターをゲートウェイに保持します。生のプロンプトやモデルの回答は、利用枠の台帳に保存しません。提供元での処理には、その提供元の適用される規約が適用されます。端末内の手動記録にAIやクラウド同期は必要ありません。';

  @override
  String get legalPrivacyS5Heading => '5. GDPR／KVKKに基づく権利';

  @override
  String get legalPrivacyS5P1 => 'GDPRおよびKVKKに基づき、次の権利があります。';

  @override
  String get legalPrivacyS5P2 => '• データへのアクセスとコピーの請求（「自分」→「書き出し」）';

  @override
  String get legalPrivacyS5P3 => '• データの訂正';

  @override
  String get legalPrivacyS5P4 =>
      '• アカウントとデータの削除請求（「設定」→「アカウント」→「アカウントを完全に削除」、またはウェブ上の削除手順）。端末内の結果だけでは、リモートでの削除は証明されません。別途確認をお待ちください。運用上または法律上必要な場合、削除の受領記録、サービスのエラーログ、セキュリティや監査の記録、ストアの請求履歴を保持する場合があります。';

  @override
  String get legalPrivacyS5P5 => '• 処理への異議申し立て';

  @override
  String get legalPrivacyS5P6 => '• 別のサービスへのデータの移行（JSON書き出し）';

  @override
  String get legalPrivacyS6Heading => '6. 子どものプライバシー';

  @override
  String get legalPrivacyS6P1 => 'LifeOSは成人専用です。ご利用には18歳以上である必要があります。';

  @override
  String get legalPrivacyS7Heading => '7. 変更';

  @override
  String get legalPrivacyS7P1 =>
      'このポリシーを変更する場合は、アプリ内で通知します。重要な変更については、改めて同意を求めます。';

  @override
  String get legalTermsTitle => '利用規約';

  @override
  String get legalTermsUpdatedDate => '2026年10月20日';

  @override
  String get legalTermsContact => '法律上のご質問や苦情：support@yulalab.com';

  @override
  String get legalTermsS1Heading => '1. サービスの内容';

  @override
  String get legalTermsS1P1 =>
      'LifeOSは、健康、家計、学習、暮らし、車両のデータを一つのアプリで記録できる、個人の暮らしのためのOSです。情報提供のみを目的とし、医療、金融、法律上の助言ではありません。';

  @override
  String get legalTermsS2Heading => '2. アカウントに関する責任';

  @override
  String get legalTermsS2P1 =>
      'アカウントの安全性はご自身で管理するものとします。パスワードを秘密に保ってください。不正に利用された場合は、できるだけ速やかにご連絡ください。';

  @override
  String get legalTermsS3Heading => '3. サブスクリプションと料金';

  @override
  String get legalTermsS3P1 =>
      'LifeOSの基本機能は無料です。利用できるプラン名、請求期間、価格、販売状況は、購入時に署名済みのApp StoreまたはGoogle Play購入画面に表示される内容に従います。過去の購入が復元や移行のために認識される場合もあります。本書は特定のプランを提供する申し出ではありません。';

  @override
  String get legalTermsS3P2 =>
      'サブスクリプションは、ストアに表示される価格、請求期間、更新条件に従って自動更新されます。次回の請求日前に、ストアの条件に従って更新の管理や解約を行ってください。LifeOSのアンインストールやLifeOSアカウントの削除だけでは、ストアのサブスクリプションは自動で解約されません。';

  @override
  String get legalTermsS3P3 =>
      'サブスクリプションの管理や返金の申請は、購入したストアで行ってください。Apple：https://support.apple.com/118428 および https://support.apple.com/118223。Google Play：https://support.google.com/googleplay/answer/7018481 および https://support.google.com/googleplay/answer/2479637。返金の対象条件や解約の規則は、国や地域によって異なります。法令により保障される権利は影響を受けません。';

  @override
  String get legalTermsS4Heading => '4. 禁止される利用';

  @override
  String get legalTermsS4P1 => 'LifeOSを次の目的で利用することは禁止されています。';

  @override
  String get legalTermsS4P2 => '• 違法行為';

  @override
  String get legalTermsS4P3 => '• 他の利用者のデータへの不正アクセス';

  @override
  String get legalTermsS4P4 => '• サービスのリバースエンジニアリング';

  @override
  String get legalTermsS4P5 => '• スパム、偽アカウントの作成、自動的なデータ収集';

  @override
  String get legalTermsS5Heading => '5. 医療・金融に関する免責事項';

  @override
  String get legalTermsS5P1 =>
      'LifeOSの健康に関する提案やAI分析は、情報提供のみを目的とします。持病や症状については医師に、お金に関する判断は金融の専門家にご相談ください。';

  @override
  String get legalTermsS6Heading => '6. 責任の制限';

  @override
  String get legalTermsS6P1 =>
      'LifeOSは「現状有姿」で提供されます。中断やエラーがなく動作することは保証されません。データの喪失や、直接・間接の損害について責任を負いません。定期的なバックアップをおすすめします。';

  @override
  String get legalTermsS7Heading => '7. 利用の終了';

  @override
  String get legalTermsS7P1 =>
      '本規約に違反した場合、アカウントを停止または閉鎖する権利を留保します。ご自身でもいつでも削除できます（「設定」→「アカウント」→「アカウントを完全に削除」）。';

  @override
  String get legalTermsS8Heading => '8. 準拠法';

  @override
  String get legalTermsS8P1 => '本規約はトルコ共和国の法律に準拠します。紛争はイスタンブールの裁判所の管轄に属します。';

  @override
  String get routerMissingDateParam => '日付パラメーターがありません';

  @override
  String get routerMissingTrackerId => '測定IDがありません';

  @override
  String get routerMissingTaskId => 'タスクIDがありません';

  @override
  String get routerNotFoundTitle => 'ページが見つかりません';

  @override
  String routerNotFoundMessage(String location) {
    return 'お探しのページは見つかりませんでした。\n$location';
  }

  @override
  String get routerNotFoundGoHomeButton => 'ホームへ';

  @override
  String get homeDomainAssets => '資産';

  @override
  String assetsHomeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '資産$count件',
      one: '資産1件',
    );
    return '$_temp0';
  }

  @override
  String assetsHomeDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '期日到来$count件',
      one: '期日到来1件',
    );
    return '$_temp0';
  }

  @override
  String get assetsTitle => '資産';

  @override
  String get assetsEmpty => '資産はまだありません。車両、家電など、管理したいものを追加しましょう。';

  @override
  String get assetsEmptyCta => '資産を追加';

  @override
  String get assetsKindVehicle => '車両';

  @override
  String get assetsKindAppliance => '家電';

  @override
  String get assetsKindElectronics => '電子機器';

  @override
  String get assetsKindOther => 'その他';

  @override
  String get assetsFuelGasoline => 'ガソリン';

  @override
  String get assetsFuelDiesel => 'ディーゼル';

  @override
  String get assetsFuelHybrid => 'ハイブリッド';

  @override
  String get assetsFuelEv => '電気自動車（EV）';

  @override
  String get assetsFuelLpg => 'LPG';

  @override
  String get assetsFuelOther => 'その他';

  @override
  String get assetsFieldName => '名前';

  @override
  String get assetsFieldPurchaseDate => '購入日（任意）';

  @override
  String get assetsFieldPurchaseCost => '購入費用（任意）';

  @override
  String get assetsFieldWarrantyUntil => '保証期限（任意）';

  @override
  String get assetsFieldInsuranceRenewal => '保険更新日（任意）';

  @override
  String get assetsFieldSerialNo => '製造番号（任意）';

  @override
  String get assetsFieldMake => 'メーカー';

  @override
  String get assetsFieldModel => 'モデル';

  @override
  String get assetsFieldModelYear => '年式';

  @override
  String get assetsFieldMileage => '走行距離（km）';

  @override
  String get assetsSectionVehicleDetails => '車両の詳細';

  @override
  String get assetsSave => '保存';

  @override
  String get assetsFormAddTitle => '資産を追加';

  @override
  String get assetsFormEditTitle => '資産を編集';

  @override
  String get assetsValidationNameRequired => '名前を入力してください';

  @override
  String get assetsEditButton => '編集';

  @override
  String get assetsSectionReminders => 'リマインダー';

  @override
  String get assetsSectionRecords => '記録';

  @override
  String get assetsReminderKindOilChange => 'オイル交換';

  @override
  String get assetsReminderKindInspection => '点検';

  @override
  String get assetsReminderKindTireSeasonal => '季節のタイヤ交換';

  @override
  String get assetsReminderKindBattery12v => '12Vバッテリー';

  @override
  String get assetsReminderKindBrakeFluid => 'ブレーキフルード';

  @override
  String get assetsReminderKindService => '整備';

  @override
  String get assetsReminderKindCustom => 'リマインダー';

  @override
  String get assetsReminderWarranty => '保証期限の終了';

  @override
  String get assetsReminderInsurance => '保険の更新';

  @override
  String get assetsDueBadge => '期日到来';

  @override
  String assetsDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'あと$days日',
      one: 'あと1日',
    );
    return '$_temp0';
  }

  @override
  String assetsKmRemaining(int km) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: '残り${km}km',
      one: '残り1km',
    );
    return '$_temp0';
  }

  @override
  String get assetsApplyTemplates => '整備スケジュールを設定';

  @override
  String get assetsApplyTemplatesSub =>
      'この車両の燃料の種類に合わせて、オイル交換、タイヤ、点検などの標準リマインダーを追加します。';

  @override
  String get assetsApplyTemplatesDone => '整備のリマインダーを設定しました。日付が近づくとここに表示されます。';

  @override
  String get assetsRemindersEmpty => 'リマインダーはまだありません。';

  @override
  String get assetsRecordsEmpty => '記録がまだありません。';

  @override
  String get assetsRecordAdd => '記録を追加';

  @override
  String get assetsRecordTypeService => '整備';

  @override
  String get assetsRecordTypeFuel => '燃料';

  @override
  String get assetsRecordTypeCharge => '充電';

  @override
  String get assetsRecordTypeInsurance => '保険';

  @override
  String get assetsRecordTypeTax => '税金';

  @override
  String get assetsRecordTypeRepair => '修理';

  @override
  String get assetsRecordTypeInspection => '点検';

  @override
  String get assetsRecordTypeOther => 'その他';

  @override
  String get assetsRecordFieldAmount => '金額（任意）';

  @override
  String get assetsRecordFieldDate => '日付';

  @override
  String get assetsRecordFieldOdometer => '積算走行距離（km、任意）';

  @override
  String get assetsRecordFieldEnergy => '電力量（kWh、任意）';

  @override
  String get assetsRecordFieldNote => 'メモ（任意）';

  @override
  String get assetsDeleteConfirmTitle => '資産を削除しますか？';

  @override
  String get assetsDeleteConfirmBody => '関連する記録とリマインダーも削除されます。この操作は取り消せません。';

  @override
  String get assetsDeleteConfirmConfirm => '削除';

  @override
  String get assetsDeleteConfirmCancel => 'キャンセル';

  @override
  String get assetsRecordDeleteConfirmTitle => '記録を削除しますか？';

  @override
  String get assetsRecordDeleteConfirmBody => 'この操作は取り消せません。';

  @override
  String get assetsMileageUpdate => '走行距離を更新';

  @override
  String get assetsMileageUpdateField => '現在の走行距離（km）';

  @override
  String get assetsRecordFinanceToggle => '家計にも支出として記録';

  @override
  String get assetsRecordFinanceSnack => '記録を追加 · 家計にも記録しました';

  @override
  String get assetsRecordBridgedTag => '家計に記録済み';

  @override
  String get assetsDueNotifTitle => '資産の予定日が近づいています';

  @override
  String get assetsDueNotifBody => 'リマインダーを確認してください。確認なしに記録されることはありません。';

  @override
  String get importTitle => 'データを読み込む';

  @override
  String get importIntro =>
      'あなたのデータは、あなたのものです。別のアプリから書き出したファイルを選ぶと、LifeOSに取り込む前にすべての行を確認し、承認できます。';

  @override
  String get importSupportedFormats =>
      '対応形式：Fuelio · Drivvo · Daylio · Loop Habit Tracker · 汎用CSV';

  @override
  String get importPickFile => 'ファイルを選択';

  @override
  String get importDrivvoUnsupported =>
      'このDrivvoファイルの形式を確認できませんでした。共有いただければ、対応を追加します。';

  @override
  String get importGenericPreviewTitle => '最初の5行';

  @override
  String get importHasHeader => '最初の行は見出し';

  @override
  String get importColumnDate => '日付 *';

  @override
  String get importColumnAmount => '金額 *';

  @override
  String get importColumnType => '種類';

  @override
  String get importColumnCategory => 'カテゴリ';

  @override
  String get importColumnNote => 'メモ';

  @override
  String get importColumnNone => 'なし';

  @override
  String importColumnGeneric(int index) {
    return '列$index';
  }

  @override
  String get importPreviewButton => 'プレビュー';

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
    return '読み取り$_temp0行 · エラー$_temp1件';
  }

  @override
  String importErrorLine(int line, String reason) {
    return '$line行目：$reason';
  }

  @override
  String get importReasonBadDate => '日付を読み取れませんでした';

  @override
  String get importReasonBadNumber => '数値を読み取れませんでした';

  @override
  String get importReasonMissingField => '必須項目がありません';

  @override
  String get importReasonUnknownMood => '気分のラベルを認識できません';

  @override
  String get importReasonEmptyRow => '空の行';

  @override
  String get importReasonTooFewColumns => '列数が不足しています';

  @override
  String get importWarnMultiVehicle => 'このファイルには複数の車両があります。最初の車両の記録だけを読み取りました。';

  @override
  String importFormatDetected(String format) {
    return '形式：$format';
  }

  @override
  String get importFormatFuelio => 'Fuelio';

  @override
  String get importFormatDaylio => 'Daylio';

  @override
  String get importFormatLoopHabits => 'Loop Habit Tracker';

  @override
  String get importFormatGenericFinance => '汎用CSV';

  @override
  String get importFormatDrivvo => 'Drivvo';

  @override
  String get importTargetVehicleLabel => '対象の車両';

  @override
  String get importTargetVehicleMissing =>
      '先に「資産」で車両を追加してください。給油と費用の行には、対象の車両が必要です。';

  @override
  String get importTargetVehicleMissingCta => '資産へ';

  @override
  String get importTargetHabitsTitle => '習慣の対応付け';

  @override
  String get importSkipHabit => 'スキップ';

  @override
  String get importIncludeDuplicates => '重複する行も追加';

  @override
  String get importIncludeDuplicatesWarn =>
      '重複した行も書き込むため、一日の合計が実際より大きくなる場合があります。';

  @override
  String importPlanSummary(int apply, int duplicate, int noTarget) {
    return '書き込み$apply件 · 重複$duplicate件 · 対象なし$noTarget件';
  }

  @override
  String get importDecisionApply => '適用';

  @override
  String get importDecisionDuplicate => '重複';

  @override
  String get importDecisionNoTarget => '対象なし';

  @override
  String get importApplyCta => '読み込む';

  @override
  String get importResultTitle => '読み込み完了';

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
    return '書き込み$_temp0件 · 重複$_temp1件を除外 · 対象なし$_temp2件を除外';
  }

  @override
  String importResultByKind(String parts) {
    return '$partsを書き込みました';
  }

  @override
  String get importKindFinanceExpense => '支出';

  @override
  String get importKindFinanceIncome => '収入の記録';

  @override
  String get importKindMood => '気分の記録';

  @override
  String get importKindFuelRecord => '給油の記録';

  @override
  String get importKindCostRecord => '支出の記録';

  @override
  String get importKindHabitCheck => '習慣のチェック';

  @override
  String get importDoneCta => '完了';

  @override
  String get importRestartCta => '別のファイルを読み込む';

  @override
  String get settingsRowImportTitle => 'データを読み込む';

  @override
  String get settingsRowImportSub => 'Fuelio、Daylio、Loop、CSVからデータを取り込む';

  @override
  String get yourDataNoLockIn =>
      'あなたのデータは、あなたのものです。いつでも書き出せ、別のアプリから取り込むこともできます。';

  @override
  String get exportNoLockInIntro => '囲い込みはありません。ここから書き出したものはすべて、ご自身で保持できます。';

  @override
  String get importMoodMapTitle => '気分のラベルを対応付け';

  @override
  String get importMoodMapSub =>
      'このファイルには、標準では認識できない独自の気分ラベルがあります。それぞれを段階に対応付けるか、スキップしてください。';

  @override
  String get importMoodMapSkip => 'スキップ';

  @override
  String get importMoodLevel1 => '1 最悪';

  @override
  String get importMoodLevel2 => '2 悪い';

  @override
  String get importMoodLevel3 => '3 いまひとつ';

  @override
  String get importMoodLevel4 => '4 良い';

  @override
  String get importMoodLevel5 => '5 最高';

  @override
  String get importMoodMapContinue => '続ける';

  @override
  String get importDecimalSep => '小数点の区切り';

  @override
  String get importDecimalSepAuto => '自動';

  @override
  String get importDecimalSepDot => 'ドット（1234.56）';

  @override
  String get importDecimalSepComma => 'カンマ（1234,56）';

  @override
  String get importReasonAmbiguousNumber => '数値があいまいです。小数点の区切りを選んでください';

  @override
  String get importWarnMultiMood => '同じ日に複数の気分の記録がある場合、ファイル内の最後の記録だけを保持しました。';

  @override
  String get coursesTitle => '講座';

  @override
  String get coursesEmpty => '講座はまだありません。学校の授業、オンライン講座、勉強している本などを追加しましょう。';

  @override
  String get coursesEmptyCta => '講座を追加';

  @override
  String get booksAddCta => '本を追加';

  @override
  String get booksEditTitle => '本を編集';

  @override
  String get courseFormAddTitle => '講座を追加';

  @override
  String get courseFormEditTitle => '講座を編集';

  @override
  String get courseFormFieldName => '名前';

  @override
  String get courseFormFieldPlatform => 'プラットフォーム（任意）';

  @override
  String get courseFormFieldStartDate => '開始日';

  @override
  String get courseFormFieldEndDate => '終了日（任意）';

  @override
  String get courseFormFieldProgress => '進捗（%）';

  @override
  String get courseFormFieldCertificateUrl => '修了証のURL（任意）';

  @override
  String get courseFormSave => '保存';

  @override
  String get courseFormValidationNameRequired => '名前を入力してください';

  @override
  String get courseFormValidationCertificateUrl =>
      '有効なリンクを入力してください（http://またはhttps://で始まるもの）';

  @override
  String get courseFormValidationEndDate => '終了日は開始日より前にはできません';

  @override
  String get courseTypeSchool => '学校';

  @override
  String get courseTypeOnline => 'オンライン';

  @override
  String get courseTypeSelfStudy => '独学';

  @override
  String get courseTypeBook => '本';

  @override
  String coursesProgressPct(int pct) {
    return '$pct%';
  }

  @override
  String get coursesCertificateOpen => '修了証を開く';

  @override
  String get coursesDeleteConfirmTitle => '講座を削除しますか？';

  @override
  String get coursesDeleteAlso => '学習記録と週間目標も削除されます。';

  @override
  String get coursesDeleteConfirmBody => 'この操作は取り消せません。';

  @override
  String get coursesDeleteConfirmConfirm => '削除';

  @override
  String get coursesDeleteConfirmCancel => 'キャンセル';

  @override
  String get daySummaryPrefix => '今日：';

  @override
  String daySummaryLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'レッスン$count件',
      one: 'レッスン1件',
    );
    return '$_temp0';
  }

  @override
  String daySummaryRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ルーティン$count件',
      one: 'ルーティン1件',
    );
    return '$_temp0';
  }

  @override
  String daySummaryWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '運動$count件',
      one: '運動1件',
    );
    return '$_temp0';
  }

  @override
  String get entitlementRepairTitle => 'サブスクリプションを確認できませんでした';

  @override
  String get entitlementRepairBody =>
      'このアカウントのサブスクリプションを確認できませんでした。購入時に使ったLifeOSアカウントでログインし、再試行してください。解決しない場合は、サポートにお問い合わせください。';

  @override
  String get entitlementRepairAction => '確認を再試行';

  @override
  String get entitlementRepairBusy => '確認中…';

  @override
  String get providerKeysTitle => '提供元のキー';

  @override
  String get providerKeysSubtitle => '端末の安全な保存領域で提供元へのアクセスを管理';

  @override
  String get providerStateNotConfigured => '未設定';

  @override
  String get providerStateStoredUnverified => '保存済み・未検証';

  @override
  String get providerStateActiveVerified => '有効・検証済み';

  @override
  String get providerStateAccessDisabled => 'アクセス無効';

  @override
  String get providerStateStorageUnavailable => '保存領域を利用できません';

  @override
  String get providerKeyFieldLabel => '提供元のキー';

  @override
  String get providerSaveUnverified => '未検証のまま保存';

  @override
  String get providerVerify => '検証';

  @override
  String get providerRemoveKey => 'キーを削除';

  @override
  String get providerKeyRemoved => 'キーを削除しました';

  @override
  String get providerKeyRemovalIncomplete => '提供元へのアクセスは無効です。安全な削除は完了していません';

  @override
  String get v6AppearanceTitle => '外観';

  @override
  String get v6ReduceGlass => '透明効果を減らす';

  @override
  String get v6ReduceGlassHelp => '読みやすい不透明な背景を使います。';

  @override
  String get v6ReduceMotion => '動きを減らす';

  @override
  String get v6AppearanceSaveFailed => '設定を保存できませんでした。再試行してください。';

  @override
  String get v6DailyFlow => '一日の流れ';

  @override
  String get v6Mood => '気分';

  @override
  String v6OpenArea(String area) {
    return '$areaのツール';
  }

  @override
  String v6AddRecord(String area) {
    return '$areaに記録を追加';
  }

  @override
  String get v6RecordsUnavailable => '記録を読み込めませんでした';

  @override
  String get v6TodayRecords => '今日の記録';

  @override
  String get v6Pending => '期日を迎えたリマインダー';

  @override
  String get v6JournalFocus => 'メモを追加';

  @override
  String get v6Tasks => 'タスク';

  @override
  String get v6Inventory => '持ち物';

  @override
  String get v6Study => '学習';

  @override
  String get v6NoRecords => '記録がまだありません';

  @override
  String get nightBootPreparing => 'ワークスペースを準備中…';

  @override
  String get nightBootMigrating => '端末内のデータを更新中…';

  @override
  String get nightBootMigrationHint => '数秒かかる場合があります。';

  @override
  String get nightBootSecurity => '安全な保存領域を準備中…';

  @override
  String get nightBootKeepOpen => 'LifeOSを開いたままお待ちください。';

  @override
  String get todayCaptureUncertain =>
      '一部の記録は保存された可能性があります。修正して入力する前に、記録を確認してください。この下書きが再送信されることはありません。';

  @override
  String get todayCaptureBeforeWriteError =>
      '確認画面を開けませんでした。何も保存されていません。下書きから再試行できます。';

  @override
  String get brainZReportPreviewTitle => '保存前に確認';

  @override
  String get brainZReportPreviewBody =>
      'まだ何も保存されていません。値を確認し、保存する新しい測定値を選んでください。既存の測定値と「今日」の記録は変更されません。';

  @override
  String get brainZReportAlreadyRecorded =>
      'この日の測定値はすでに記録されています。元の記録を保持し、重複して追加しません。';

  @override
  String get brainZReportRejected =>
      '未対応の単位や競合するデータがある一部の測定値は除外されました。元の記録を確認してください。';

  @override
  String get brainZReportConfirmSelected => '選択した測定値を保存';

  @override
  String get brainZReportDiscardPreview => 'プレビューを破棄';

  @override
  String get brainZReportUndoSaved => 'この保存を取り消す';

  @override
  String get brainZReportUndoScope => 'この画面を開いている間は、記録が変更されていなければ今回の保存を取り消せます。';

  @override
  String get brainZReportReviewFailed =>
      '保存または取り消しを完了できませんでした。既存のデータは保持されています。再度確認してください。記録が変わっている場合は、元の記録で確認してください。';

  @override
  String get brainZReportSaveUndone => '今回の保存を取り消しました。以前の記録は変更されていません。';

  @override
  String get aiGatewayTitle => 'オンラインAI';

  @override
  String get aiGatewayDescription =>
      'オンラインAIでは、テキストごとに個別の承認が必要です。AIの提供元に送信されるのは、あなたが承認したテキストだけです。AIを使わなければ何も共有されません。一日の上限と利用可否はサーバーで管理されます。手動の記録はAIなしで利用できます。';

  @override
  String get aiGatewayStatusAvailable => 'オンラインAIを利用できます。';

  @override
  String get aiGatewayStatusUnavailable => '現在、オンラインAIは利用できません。';

  @override
  String get aiGatewayUnavailable =>
      'AIを利用できないか、セッションの確認が必要です。テキストは保持されています。手動入力を利用できます。';

  @override
  String get aiGatewayPaused =>
      'AIはこちら側でしばらく一時停止しています。テキストは保持され、何もカウントされていません。手動入力を使えます。';

  @override
  String get aiGatewayLimit => 'AIの利用上限に達しました。テキストは保持されています。手動入力は引き続き利用できます。';

  @override
  String get aiShareTitle => 'このテキストをAIと共有しますか？';

  @override
  String aiShareBody(String provider, String model, int limit) {
    return 'このテキストは、確認できる記録に変換するため、または質問に答えるため、LifeOSのサーバーを経由して$provider（モデル：$model）に送信されます。テキストには、あなたが書いた健康情報やその他の機微な個人情報が含まれる場合があり、米国に移転されて処理されます。ほかの記録、音声、写真は添付されません。LifeOSはテキストとAIの回答を自社サーバーに保存しません。Anthropicは自社の商用規約に従ってこれらを保持します。Anthropicの商用規約によれば、これらはモデルのトレーニングに使用されません。送信後にテキストを取り消すことはできません。一日の上限はAIリクエスト$limit回です。下のテキストを確認してください。';
  }

  @override
  String get aiShareSend => '同意して送信';

  @override
  String get aiShareConsentLabel =>
      'このリクエストのために、含まれる健康情報も含め、このテキストが米国でAnthropicにより処理されることに明示的に同意します。';

  @override
  String get aiSharePrivacyLink => 'プライバシーポリシー';

  @override
  String get aiShareProviderAnthropic => 'Anthropic, PBC（米国）';

  @override
  String get aiAnswerQuestionOnly => '質問の内容だけをもとにしています。保存済みの履歴は共有されていません。';

  @override
  String get aiAnswerUnsourcedAmountsNote =>
      'この回答の金額はあなたの記録に基づいておらず、正確でない可能性があります。ご自身のデータについては「記録に質問」をご利用ください。';

  @override
  String get aiGatewayReviewRequired =>
      '前回のAI処理の結果が不明です。テキストは保持されています。約10分後に新しいAIリクエストを送信できます。手動での記録は引き続き利用できます。';

  @override
  String get aiGatewayNotRetryable =>
      'このテキストの前回の処理結果が不明なため、まだ再送信できません。テキストは保持されています。約10分後にもう一度お試しいただくか、手動で記録してください。';

  @override
  String get aiGatewayModelRefused => 'AIはこのリクエストに応答しませんでした。テキストは保持されています。';

  @override
  String get aiGatewayModelOutputInvalid =>
      'AIの応答を利用できませんでした。テキストは保持されています。後でもう一度お試しください。';

  @override
  String get supportSummaryTitle => 'サポート用の概要';

  @override
  String get supportSummaryDescription =>
      'コピーする前に内容を確認してください。アプリとビルドのバージョン、OS、UTCでの作成日時、データスキーマのバージョン、保存済みの同期ステータスコードが含まれます。取得できない値は不明のままです。ログや個人的な内容は含まれません。自動送信は行われません。';

  @override
  String get supportSummaryGenerate => '概要を作成';

  @override
  String get supportSummaryRefresh => '概要を更新';

  @override
  String get supportSummaryCopy => '概要をコピー';

  @override
  String get supportSummaryCopied => '概要をコピーしました';

  @override
  String get supportSummaryCopyFailed => '概要をコピーできませんでした。もう一度お試しください。';

  @override
  String get supportSummaryGenerateFailed => '概要を作成できませんでした。もう一度お試しください。';

  @override
  String get legalPrivacyS4P2 =>
      '音声日記とZ-Reportでは、システムの音声認識を使用する場合があります。お使いの端末、OS、設定によっては、音声サービスの提供元がネットワーク経由で音声を処理する場合があります。利用可能性や端末内だけでの処理は保証されません。代わりにテキストを手入力することもできます。';

  @override
  String get healthPss10CollectionPaused =>
      '尺度の利用許諾と各言語版を確認している間、PSS-10の新しいアンケートは一時的に利用できません。既存の記録に変更はありません。その他のストレス記録機能は引き続き利用できます。';

  @override
  String get financeManualPendingNotice =>
      '以前の記録が未完了の可能性があります。その記録の処理を再開するか、「家計 · 新しい取引」を選んで別の記録を開始してください。';

  @override
  String get financeManualResumeButton => '記録の処理を再開';

  @override
  String get settingsReauthTitle => '安全のため、もう一度ログインしてください';

  @override
  String get settingsReauthBody =>
      'アカウントを削除するには、最後のログインが10分以内である必要があります。このアカウントでもう一度ログインしてください。アカウントは削除されていません。';

  @override
  String get settingsReauthButton => 'もう一度ログイン';

  @override
  String get settingsReauthButtonSemantics => 'アカウントの削除を続けるため、もう一度ログイン';

  @override
  String get settingsReauthCancelled => 'ログインが完了しませんでした。アカウントは削除されていません。';

  @override
  String get settingsReauthOtherAccount =>
      '別のアカウントでログインしたため、削除は続行されませんでした。どのアカウントも削除されていません。';

  @override
  String get settingsReauthStillRequired =>
      '最近ログインしたことを確認できませんでした。アカウントは削除されていません。もう一度お試しください。';

  @override
  String get settingsAccountOwnerDeletionUnavailable =>
      '現在、このアカウントだけを安全に削除できることを確認できません。アカウントと端末内の記録は削除されていません。';

  @override
  String get todayStressComputationHeader =>
      'ストレス指数 — 計算方法\n\nスコア = Σ（重み × 正規化値）× 100';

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
    return '▸ $name$suffix\n   元の値：$raw\n   $formula\n   正規化値：$normalized\n   重み：$weight\n   寄与：$contribution';
  }

  @override
  String todayStressComputationFooter(
    String total,
    String score,
    String level,
  ) {
    return '合計 = $total\nスコア = $score/100（$level）\n\n参考文献\n  HRV RMSSD — Task Force, Circulation 1996\n  TRIMP — Banister 1991\n  NASA-TLX — Hart & Staveland 1988';
  }

  @override
  String aiSummaryHealth(String details) {
    return '🏥 健康：$details';
  }

  @override
  String aiSummaryCalories(String value) {
    return '$value kcal';
  }

  @override
  String aiSummaryProtein(String value) {
    return 'タンパク質 $value g';
  }

  @override
  String aiSummaryWater(String value) {
    return '水 $value ml';
  }

  @override
  String aiSummarySleep(String value) {
    return '睡眠 $value 時間';
  }

  @override
  String aiSummaryCardio(String value) {
    return '有酸素運動 $value 分';
  }

  @override
  String get aiSummaryWorkoutDone => 'トレーニング ✓';

  @override
  String aiSummaryFinance(String type, String amount) {
    return '💰 $type: $amount';
  }

  @override
  String get aiSummaryTxInvest => '投資';

  @override
  String get aiSummaryTxWithdraw => '引き出し';

  @override
  String aiSummaryStudy(String minutes) {
    return '📚 学習：$minutes 分';
  }

  @override
  String aiSummaryAlignment(String score) {
    return '🎯 一致度：$score/100';
  }

  @override
  String aiSummaryUnknown(String reason) {
    return '❓ 解釈できませんでした：$reason';
  }

  @override
  String healthStressAverage(String value) {
    return '平均：$value/10';
  }

  @override
  String healthCardioFactorValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get healthCardioFactorAge => '年齢';

  @override
  String get healthCardioFactorSystolic => '収縮期血圧';

  @override
  String get healthCardioFactorTotalCholesterol => '総コレステロール';

  @override
  String get healthCardioFactorMaleSex => '男性';

  @override
  String get healthCardioFactorSmoking => '現在の喫煙';

  @override
  String get receiptScanAction => 'レシートを読み取る';

  @override
  String get receiptScanRationaleTitle => 'レシートを読み取る';

  @override
  String get receiptScanRationaleBody =>
      'カメラはこの読み取りのためだけに開きます。レシートは端末内で読み取られ、画像は保存も送信もされません。見つかった金額・日付・店名は、確認のために表示されます。';

  @override
  String get receiptScanContinue => '続ける';

  @override
  String get receiptScanCancel => 'キャンセル';

  @override
  String get receiptScanUnavailable => 'いまはレシートを読み取れません。金額を入力して記録できます。';

  @override
  String get receiptScanNoTotal =>
      'このレシートで合計が見つかりませんでした。レシート全体を写してもう一度試すか、金額を入力してください。';

  @override
  String get receiptScanFallbackLabel => 'レシート';

  @override
  String receiptScanSheetDated(String date) {
    return 'レシートの日付：$date。画像は端末内で読み取られ、保存されていません。';
  }

  @override
  String receiptScanSheetUndated(String date) {
    return 'レシートの日付がはっきりしないため、$date の記録として保存されます。画像は端末内で読み取られ、保存されていません。';
  }

  @override
  String get mcpSettingsTitle => 'AIクライアントと接続';

  @override
  String get mcpSettingsSub => '自分のAIアプリに読み取り専用アクセス';

  @override
  String get mcpIntro =>
      '選んだカテゴリの要約を、自分のAIアプリ（Claude、ChatGPTなど）から読み取り専用で参照できるようにします。';

  @override
  String get mcpConsent =>
      'この接続では、選んだカテゴリの要約が暗号化されてサーバーに保存されます。AIクライアントが要求したときだけサーバーが一時的に開き、保存しません。トークンを持つ人は誰でもこの要約を読めます。共有しないでください。';

  @override
  String get mcpLabelField => '接続名';

  @override
  String get mcpCategoriesLabel => 'カテゴリ';

  @override
  String get mcpCategoryOffHint => 'メンターメモリーでオフ';

  @override
  String get mcpDurationLabel => '期間';

  @override
  String mcpDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days',
      one: '$days',
    );
    return '$_temp0日';
  }

  @override
  String get mcpCreate => '接続を作成';

  @override
  String get mcpNoCategory => 'カテゴリを1つ以上選んでください。';

  @override
  String get mcpTokenOnceTitle => 'トークンを今コピー';

  @override
  String get mcpTokenOnceBody =>
      'このトークンは再表示されません。持っている人は誰でも要約を読めます。共有しないでください。';

  @override
  String get mcpCopy => 'コピー';

  @override
  String get mcpCopied => 'コピーしました';

  @override
  String get mcpDone => '完了';

  @override
  String get mcpConnections => 'あなたの接続';

  @override
  String mcpExpires(String date) {
    return '$dateに終了';
  }

  @override
  String get mcpRevoked => '取り消し済み';

  @override
  String get mcpRevokeWaiting => 'このスマートフォンでは終了しました。サーバーに接続でき次第、サーバーにも伝えます。';

  @override
  String get mcpRevoke => '取り消す';

  @override
  String get mcpAccessLog => 'アクセスログ';

  @override
  String get mcpAccessLogEmpty => 'まだアクセスはありません。';

  @override
  String mcpAccessEntry(String tool, String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$tool · $category · $_temp0件';
  }

  @override
  String get mcpUnavailable => '接続サーバーはまだ準備ができていません。';

  @override
  String get mcpApproveTitle => 'アクセスのリクエスト';

  @override
  String mcpApproveWho(String client, String host) {
    return '$client があなたの記録の要約を読みたいと求めています。応答は $host に送られます。';
  }

  @override
  String get mcpPeriodLabel => 'データの期間：直近';

  @override
  String get mcpApproveSample => '受け取る内容の例';

  @override
  String get mcpApproveSampleEmpty => 'この期間、これらの分野には何もありません。';

  @override
  String mcpApproveKinds(String kinds) {
    return '日ごとに共有される項目：$kinds。';
  }

  @override
  String get mcpApprovePatterns => 'この期間にそれらの間で見つかったパターンも共有されます。';

  @override
  String get mcpApproveSampleFailed => '要約を作成できなかったため、今は何も共有できません。';

  @override
  String mcpApproveEnds(String client) {
    return 'アクセスは $client が受け取ってから15分後に終わり、取り消せばすぐに終わります。';
  }

  @override
  String mcpApproveHealthClosed(String client) {
    return '$client は健康の分野を求めました。健康の記録は外部アプリと共有されません。';
  }

  @override
  String get mcpApproveHealthNote =>
      'Apple ヘルスケアや Health Connect のデータは共有されません。';

  @override
  String get mcpApproveIrreversible => 'アプリがすでに読んだ内容は取り消せません。';

  @override
  String mcpApproveCountry(String client, String country) {
    return '$client の所在国：$country。許可した内容はアプリの外に出て、そこへ送られます。';
  }

  @override
  String mcpApproveOwnTerms(String client) {
    return '$client が受け取った内容には、LifeOS ではなくそのサービス自身の規約が適用されます。';
  }

  @override
  String mcpApproveTrainingNo(String client) {
    return '規約によると、$client はこのデータで AI モデルを学習させません。';
  }

  @override
  String mcpApproveTrainingYes(String client) {
    return '規約によると、$client はこのデータで AI モデルを学習させることがあります。';
  }

  @override
  String mcpApproveTrainingChoice(String client) {
    return '規約によると、このデータで AI モデルを学習させてよいかは $client の設定で選べます。';
  }

  @override
  String get mcpApproveTermsLink => '規約を読む';

  @override
  String get mcpApproveAllow => '許可';

  @override
  String get mcpApproveDeny => '拒否';

  @override
  String mcpApproveDone(String client) {
    return 'アクセスを許可しました。$client に戻れます。';
  }

  @override
  String get mcpApproveRefused => 'このリクエストには応答できません。送信したアプリが不明か、リンクが不完全です。';

  @override
  String get mcpApproveConsent => 'まずプライバシー設定で外部アプリへのアクセスを許可してください。';

  @override
  String get mcpServerAddress => 'AI アプリ用のアドレス';

  @override
  String get mcpServerAddressHint => 'このアドレスを AI アプリに追加してください。以後、毎回ここで承認を求めます。';

  @override
  String get aiReportEmailAction => 'サポートにメールで送信';

  @override
  String get aiReportIncludeAnswer => '回答の本文を含める';

  @override
  String get aiReportEmailSubject => 'LifeOS AI回答の報告';

  @override
  String aiReportNoMail(String email) {
    return 'メールアプリが見つかりません。$email へご連絡ください。';
  }

  @override
  String get crisisTitle => 'あなたはひとりではありません';

  @override
  String get crisisBody =>
      '書いてくれてありがとう。LifeOSは緊急時には助けになれません。このテキストはAIに送信されていません。差し迫った危険がある場合は、地域の緊急通報番号に電話してください。下から、お住まいの国の無料で秘密が守られる相談窓口を探せます。';

  @override
  String get crisisFindHelpline => '相談窓口を探す';

  @override
  String get crisisClose => '閉じる';

  @override
  String get settingsRowCoachingTitle => 'コーチング';

  @override
  String get settingsRowCoachingSub => 'コーチングの口調を選ぶ';

  @override
  String get settingsRowMemoryTitle => 'メモリー';

  @override
  String get settingsRowMemorySub => '確認済みの記録からLifeOSが覚えていること';

  @override
  String get settingsMemoryHeroNoAi => 'LifeOSが覚えていること。';

  @override
  String mentorAnswerNoLink(String a, String b) {
    return '記録の中では、$aと$bの間にまだ一貫したつながりはありません。';
  }

  @override
  String get aiShareTemporaryNote =>
      '一時チャット：LifeOSのサーバーはこのテキストも、その照合用の値（フィンガープリント）も保存しません。1日のAI上限のために、このリクエストのアカウント、ID、ログインセッション、時刻、種類、プラン、料金表、トークン数での長さ、費用、完了したかどうかだけを記録します。';

  @override
  String dataGoesTo(String places) {
    return '送信先：$places。';
  }

  @override
  String get dataPlaceThisPhone => 'この端末';

  @override
  String get dataPlaceLifeosServer => 'LifeOSのサーバー（Supabase）';

  @override
  String dataPlaceAiProvider(String provider) {
    return 'オンラインAIの提供元である$provider';
  }

  @override
  String get dataPlaceApprovedAiText =>
      'LifeOSのサーバー経由でオンラインAIへ（毎回あなたが承認したテキストのみ）';

  @override
  String get dataPlaceCrashService => 'クラッシュレポートサービスのSentry';

  @override
  String get dataPlaceExternalTool => 'あなたが接続する外部AIツール';

  @override
  String get aiMadeTag => 'AIが作成';

  @override
  String get dataPlaceSpeechService => '端末の音声認識サービス（音声がオンラインで処理されることがあります）';

  @override
  String get dataPlaceAiProviderUnnamed => 'オンラインAIの提供元（送信のたびに事前に表示）';

  @override
  String get mcpConsentNeeded => '外部AIアクセスがオフのため、何も送信されていません。先に「許可」でオンにしてください。';

  @override
  String aiShareHistoryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return 'このチャットの直近 $_temp0 件のメッセージ（あなたの質問と AI の回答）も文脈として送信されます。LifeOS はこれらをサーバーに保存しません。';
  }

  @override
  String get aiAnswerConversationOnly =>
      'このチャットの内容だけをもとにしています。保存済みの記録は共有されていません。';

  @override
  String get brainChatNew => '新しいチャット';

  @override
  String get brainChatDeviceOnly => 'このチャットはこの端末のメモリ上にのみ存在し、保存も同期もされません。';

  @override
  String get xferFeatureName => '機種変更します';

  @override
  String get xferNewPhoneEntry => '古い端末のバックアップがあります';

  @override
  String get xferSettingsSub => '暗号化したファイルで、データを新しい端末に移せます';

  @override
  String get xferExportIntro =>
      'データを入れた暗号化ファイルと、コードを作成します。ファイルを新しい端末に入れ、そこでコードを入力してください。ファイルを共有しない限り、この端末から外に出るものはありません。';

  @override
  String get xferExportCreate => '移行ファイルを作成';

  @override
  String get xferExportWorking => 'ファイルを準備しています…';

  @override
  String get xferExportCodeTitle => '移行コード';

  @override
  String get xferExportCodeNote =>
      'このコードを書き留めるか、安全な場所に保管してください。コードがないとファイルは開けず、アプリもコードを保存しません。コードをファイルと一緒に送らないでください。';

  @override
  String get xferExportShare => 'ファイルを共有';

  @override
  String xferExportErrKeys(String contact) {
    return 'この端末のセキュリティキーを読み取れなかったため、何もまとめられませんでした。何も変更されていません。もう一度お試しください。繰り返し起こる場合は、$contactまでご連絡ください。';
  }

  @override
  String xferExportErrDatabase(String contact) {
    return 'データをまとめるために開くことができませんでした。何も変更されていません。もう一度お試しください。繰り返し起こる場合は、$contactまでご連絡ください。';
  }

  @override
  String get xferExportErrConsistency =>
      '現在、データの整合性のあるコピーを作成できませんでした。何も変更されていません。ほかのアプリを閉じて、もう一度お試しください。';

  @override
  String get xferExportErrVerify =>
      'コピーを確認できなかったため、ファイルは作成されていません。何も変更されていません。もう一度お試しください。';

  @override
  String xferExportErrUnsupported(String contact) {
    return 'この端末には、このバージョンでは安全にまとめられないデータファイルがあるため、移行ファイルは作成されませんでした。データが欠けたファイルは、ファイルがないよりも悪いからです。この端末のデータはそのままです。$contactまでご連絡ください。移行をお手伝いします。';
  }

  @override
  String xferExportErrOther(String contact) {
    return '移行ファイルを作成できませんでした。何も変更されていません。もう一度お試しください。繰り返し起こる場合は、$contactまでご連絡ください。';
  }

  @override
  String get xferContactSupport => 'サポートに連絡';

  @override
  String get xferRestoreIntro =>
      '古い端末で作成した移行ファイルを選び、そのコードを入力してください。LifeOSのデータがまだない端末でのみ利用できます。';

  @override
  String get xferRestorePickFile => '移行ファイルを選択';

  @override
  String xferRestoreFileChosen(String name) {
    return 'ファイル：$name';
  }

  @override
  String get xferRestoreCodeLabel => '移行コード';

  @override
  String get xferRestoreStart => 'データをこの端末に移す';

  @override
  String get xferRestoreWorking => 'ファイルを確認し、データを移しています…';

  @override
  String get xferRestoreErrCodeFormat => '移行コードではないようです。確認して、もう一度お試しください。';

  @override
  String get xferRestoreErrWrong =>
      'コードが正しくないか、ファイルが破損しています。この端末では何も変更されていません。コードとファイルを確認してください。';

  @override
  String get xferRestoreErrNotPackage => 'LifeOSの移行ファイルではありません。何も変更されていません。';

  @override
  String get xferRestoreErrNewer =>
      'このファイルは、より新しいバージョンのLifeOSで作成されました。この端末のアプリを更新して、もう一度お試しください。何も変更されていません。';

  @override
  String get xferRestoreErrDamaged =>
      'ファイルが不完全か、破損しています。古い端末からもう一度コピーしてください。何も変更されていません。';

  @override
  String get xferRestoreErrHasData =>
      'この端末にはすでにLifeOSのデータがあるため、何も置き換えられていません。データの移行は、データのない端末にのみ行えます。';

  @override
  String get xferRestoreErrStorage =>
      '端末の安全な保存領域を今は読み取れませんでした。何も変更されていません。しばらくしてから、もう一度お試しください。';

  @override
  String get xferRestoreErrPlacement =>
      'データの移行が中断されました。ファイルは安全に保たれています。LifeOSを完全に終了してから開き直してください。移行は続行されます。';

  @override
  String get xferRestoreErrPending =>
      '移行がすでに進行中です。続けるには、LifeOSを完全に終了してから開き直してください。';

  @override
  String xferRestoreErrOther(String contact) {
    return 'データを移せませんでした。何も削除されていません。もう一度お試しください。繰り返し起こる場合は、$contactまでご連絡ください。';
  }

  @override
  String get xferRestoreDoneTitle => 'データがこの端末にあります';

  @override
  String get xferRestoreDoneBody => '続けるには、LifeOSを完全に終了してから開き直してください。';

  @override
  String get xferRestoreAsideNote => 'この端末で読み取れなかったファイルは、削除されず、別に保管されています。';

  @override
  String get xferResumeFailedTitle => '移行が中断されました';

  @override
  String get xferResumeFailedBody =>
      'LifeOSはデータの移行を完了できませんでした。何も削除されていません。もう一度試すか、この移行をあきらめて、アプリを通常どおり開くことができます。';

  @override
  String get xferResumeAbandon => 'この移行をあきらめる';

  @override
  String get xferLegacyTitle => '暗号化されていない古いバックアップ';

  @override
  String xferLegacyBody(int count) {
    return '以前のバージョンから残っているバックアップファイル：$count件。この端末に暗号化されずに保存されており、記録がプレーンテキストで含まれています。';
  }

  @override
  String get todayPriorityTitle => '先に確認したいこと';

  @override
  String get todayPriorityWhyNow => '今なぜか';

  @override
  String todayPriorityReasonOverdue(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日',
      one: '1日',
    );
    return '$kind：$_temp0 超過';
  }

  @override
  String todayPriorityReasonToday(String kind) {
    return '$kind：今日';
  }

  @override
  String todayPriorityReasonTomorrow(String kind) {
    return '$kind：明日';
  }

  @override
  String todayPriorityReasonInDays(String kind, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日',
      one: '1日',
    );
    return '$kind：$_temp0後';
  }

  @override
  String get todayPriorityWarrantyToday => '保証は今日で終了します';

  @override
  String get todayPriorityWarrantyTomorrow => '保証は明日で終了します';

  @override
  String todayPriorityWarrantyInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日',
      one: '1日',
    );
    return '保証は$_temp0後に終了します';
  }

  @override
  String get todayPrioritySheetRaw => 'あなたの入力';

  @override
  String get todayPrioritySheetType => '種類';

  @override
  String get todayPrioritySheetDate => '日付';

  @override
  String get todayPrioritySheetSource => 'ソース';

  @override
  String get todayPrioritySheetConfirmed => '確認日時';

  @override
  String get todayPrioritySourceUserManual => '手入力';

  @override
  String get todayPrioritySourceImportCsv => 'CSV取り込み';

  @override
  String get todayPrioritySourceHealthkit => 'ヘルスデータ';

  @override
  String get todayPrioritySourceCalendar => 'カレンダー';

  @override
  String get todayPrioritySourcePhotoOcr => '写真スキャン';

  @override
  String get todayPrioritySourceParsedAi => '入力文から解析';

  @override
  String xferLegacyHint(String feature) {
    return 'コピーを残しますか？まず「$feature」で暗号化ファイルを作成してください。';
  }

  @override
  String get xferLegacyDelete => '削除する';

  @override
  String get xferLegacyKeep => '今は残す';

  @override
  String get xferLegacyConfirmTitle => '古いバックアップファイルを削除しますか？';

  @override
  String get xferLegacyConfirmBody => 'この端末から削除され、元に戻せません。';

  @override
  String get xferLegacyDeleted => '古いバックアップファイルを削除しました。';

  @override
  String get xferLegacyShared =>
      'これらのファイルには、この端末でアプリを使ったほかの人の記録も含まれている可能性があります。';

  @override
  String get xferLegacyOnlyCopy =>
      'これらのファイルのうち1つに、アプリにない記録が含まれている可能性があります。削除すると、その記録は元に戻せません。';

  @override
  String get xferLegacyReview => '確認する';

  @override
  String get xferLegacyDeleteFailed => '古いバックアップファイルを削除できませんでした。もう一度お試しください。';

  @override
  String get xferDeviceBackupNotice =>
      'スマートフォン本体のバックアップ（iCloud または Google）には、LifeOS のデータは含まれません。機種変更の前に、ここで移行ファイルを作成してください。感謝日記の内容は、まだこのファイルに含まれません。';

  @override
  String xferBackupNotice(String feature) {
    return '新しいプレーンテキストのバックアップは作成されなくなりました。データのバックアップや移行には、設定の「$feature」をお使いください。';
  }

  @override
  String get memoryAskEntry => '記録に質問';

  @override
  String get memoryAskHint => '例：先月が期限の請求書は？';

  @override
  String get memoryAskSend => '質問';

  @override
  String get memoryNotUnderstood => '理解できませんでした。たとえば次のように聞けます：';

  @override
  String get memoryExampleBill => '先月が期限の請求書は？';

  @override
  String get memoryExampleWarranty => 'もうすぐ切れる保証はある？';

  @override
  String get memoryExampleAppointment => '今週の予約はある？';

  @override
  String get memoryUnreadable => '今は記録を読み取れないため、回答できません。後でもう一度お試しください。';

  @override
  String get memoryUnsupported => 'この質問には、まだ記録から答えられません。支出・収入・合計・健康の記録は対象外です。';

  @override
  String get memoryTopicBill => '請求書';

  @override
  String get memoryTopicAppointment => '予約';

  @override
  String get memoryTopicWarranty => '保証';

  @override
  String get memoryPeriodAll => 'すべての日付';

  @override
  String get memoryPeriodToday => '今日';

  @override
  String get memoryPeriodTomorrow => '明日';

  @override
  String get memoryPeriodThisWeek => '今週';

  @override
  String get memoryPeriodLastWeek => '先週';

  @override
  String get memoryPeriodThisMonth => '今月';

  @override
  String get memoryPeriodLastMonth => '先月';

  @override
  String get memoryPeriodUpcoming => '今後（今日から30日後まで）';

  @override
  String memoryPeriodNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日',
      one: '1日',
    );
    return '今後$_temp0';
  }

  @override
  String memoryPeriodLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日',
      one: '1日',
    );
    return '過去$_temp0';
  }

  @override
  String memoryPeriodLine(String period) {
    return '期間：$period';
  }

  @override
  String memoryHeadlineFound(int n, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$topicの記録 $n件',
      one: '$topicの記録 1件',
    );
    return '$_temp0';
  }

  @override
  String get memoryAnswerYes => 'はい';

  @override
  String memoryNoneInRange(String topic) {
    return 'この期間に確認済みの$topicの記録はありません。';
  }

  @override
  String memoryNoRecords(String topic) {
    return '確認済みの$topicの記録がまだないため、わかりません。';
  }

  @override
  String get memoryLimitsTitle => '制限';

  @override
  String get memoryLimitOnlyConfirmed => '確認した記録のみが対象です。';

  @override
  String get memoryLimitBillNoPayment =>
      '請求書には支払い状況が保存されないため、どれが支払い済みかはわかりません。';

  @override
  String get memoryLimitWarrantyEnd => '保証に保存された日付は、終了日として扱います。';

  @override
  String get memorySourcesTitle => '元の記録';

  @override
  String get memoryItemAmount => '金額';

  @override
  String get settingsStreakShowTitle => '連続記録を表示';

  @override
  String get settingsStreakShowSub => '初期設定ではオフです。1日休んでも連続記録は途切れません。';

  @override
  String get settingsStreakPauseTitle => '連続記録を一時停止';

  @override
  String get settingsStreakPauseSub =>
      '一時停止中の日は連続記録を途切れさせず、カウントもされません。オフにすると再開します。';

  @override
  String get todayFocusTitle => '今日のフォーカス';

  @override
  String get todayFocusSub => '「今日」で先に表示するものを選ぶ';

  @override
  String get todayFocusIntro => '「今日」で先に見たいものを選びます。選ばない場合は通常の並び順になります。';

  @override
  String get todayFocusAreaBills => '請求書';

  @override
  String get todayFocusAreaAppointments => '予約';

  @override
  String get todayFocusAreaWarranties => '保証';

  @override
  String get todayFocusGeneralHint => '未選択：通常の並び順を使います。';

  @override
  String get todayFocusSave => '保存';

  @override
  String get todayFocusSaved => 'フォーカスを保存しました';

  @override
  String get todayFocusOnbTitle => '「今日」で優先して表示するものは？（任意）';

  @override
  String get nehirSensitiveShow => 'センシティブな記録を表示';

  @override
  String get nehirSensitiveShowSub => 'この一日の流れに健康・お金・個人の記録を表示します。オンにするまでオフです。';

  @override
  String get nehirSensitiveJournalHidden => 'センシティブな記録がオフの間、過去の日記は表示されません。';

  @override
  String get nehirAxisPast => '過去';

  @override
  String get nehirAxisNow => '現在';

  @override
  String get nehirAxisFuture => '今後';

  @override
  String get nehirAxisDayEnd => '一日の終わり';

  @override
  String get nehirAxisTimed => '時刻あり';

  @override
  String nehirTomorrowRows(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '明日 · $_temp0 件';
  }

  @override
  String get nehirTomorrowNone => '明日 · 予定なし';

  @override
  String get nehirEmptyPlan => '今日の予定はありません。';

  @override
  String get nehirSaySomething => 'こう話しかけられます：';

  @override
  String get nehirExample1 => 'I have a doctor appointment tomorrow';

  @override
  String get nehirExample2 => 'My bills in the next 14 days?';

  @override
  String get nehirExample3 => 'もうすぐ保証が切れる機器はありますか？';

  @override
  String get nehirMood => '気分';

  @override
  String get nehirJournalHint => '日記…今、何を考えていますか？';

  @override
  String get nehirJournalSave => '保存';

  @override
  String get nehirJournalSaved => '日記を保存しました';

  @override
  String get nehirJournalReadOnly => '日記は当日のみ書けます。この日は閲覧のみです。';

  @override
  String get nehirJournalNone => 'この日の日記はありません。';

  @override
  String get nehirMore => 'もっと見る';

  @override
  String get nehirArchive => 'アーカイブ — 過去の日';

  @override
  String get nehirPrograms => 'プログラム';

  @override
  String get nehirAiJournal => 'AI日記';

  @override
  String get nehirZReport => 'Z-Report';

  @override
  String get nehirQuickTooltip => 'クイック入力';

  @override
  String get nehirQuickTitle => 'クイック入力';

  @override
  String get nehirQuickNote => '手動入力。基本の方法：話すか、質問する。';

  @override
  String get nehirSummaryTitle => '1日のまとめ';

  @override
  String get nehirSummaryNone => 'この日の記録はありません。';

  @override
  String nehirSummaryRoutines(int done, int total) {
    return 'ルーティン：$total件中$done件完了';
  }

  @override
  String nehirSummaryRecords(int n) {
    return '確認済みの記録：$n件';
  }

  @override
  String nehirSummaryWater(int ml) {
    return '水分：$ml ml';
  }

  @override
  String get nehirWaterTitle => '水分';

  @override
  String get nehirWaterAdd250 => '+250 ml';

  @override
  String get nehirWaterAdd500 => '+500 ml';

  @override
  String get nehirWaterTodayOnly => '水分は今日のみ追加できます。';

  @override
  String get nehirJumpTomorrow => '明日';

  @override
  String get nehirJumpNextWeek => '来週';

  @override
  String get nehirJumpNextMonth => '来月';

  @override
  String get nehirJumpClose => '閉じる';

  @override
  String get nehirPrevMonth => '前の月';

  @override
  String get nehirNextMonth => '次の月';

  @override
  String get nehirPrevWeek => '前の週';

  @override
  String get nehirNextWeek => '次の週';

  @override
  String get nehirWeeklySummary => '週のまとめ';

  @override
  String get nehirMonthlyDigest => '月のまとめ';

  @override
  String get nehirCellToday => '今日';

  @override
  String get nehirAmendKeepsOld => '以前の値は編集履歴に残ります。';

  @override
  String get nehirAmendSaved => '修正を保存しました。以前の値は履歴にあります。';

  @override
  String get nehirAmendFailed => '修正を保存できませんでした。記録は変更されていません。';

  @override
  String get nehirAmendNotForKind =>
      '計測と家計の記録は他の画面にも書き込まれるため、ここでは修正できません。対応する画面で編集してください。';

  @override
  String get nehirAmendFuture => '完了した記録（レシート）は未来の日付に移せません。';

  @override
  String nehirAreaFinanceToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日 $count 件の取引',
      one: '今日 1 件の取引',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaHealthToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日 $count 件の健康記録',
      one: '今日 1 件の健康記録',
    );
    return '$_temp0';
  }

  @override
  String nehirAreaLifeRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の有効なルーティン',
      one: '1 件の有効なルーティン',
    );
    return '$_temp0';
  }

  @override
  String get nehirAreasNote => '既存の分野の画面を開きます。記録はそのままの場所に残ります。';

  @override
  String get importPdfFormatNote =>
      'テキストを選択できるPDFの明細も、お使いの端末上で読み取れます。スキャンしたPDFには対応していません。';

  @override
  String get importPdfNoText =>
      'このPDFにはテキストが見つかりませんでした。スキャンされたものかもしれません。LifeOSはOCRを行いません。';

  @override
  String get importPdfNoRows => 'このPDFには、日付と金額を含む行が見つかりませんでした。';

  @override
  String get importPdfEncrypted =>
      'このPDFはパスワードで保護されているか、暗号化されています。保護を解除してもう一度お試しください。';

  @override
  String get importPdfUnreadable => 'このPDFを読み取れませんでした。ファイルが破損している可能性があります。';

  @override
  String importPdfTooManyPages(int max) {
    return 'このPDFは$maxページを超えています。分割してもう一度お試しください。';
  }

  @override
  String get nehirChangesTitle => '変化';

  @override
  String get nehirChangesPeriodLabel => '期間';

  @override
  String get nehirChangesPeriodWeek => '先週';

  @override
  String get nehirChangesPeriodMonth => '今月';

  @override
  String nehirChangesRecordDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'この期間で記録のある日：$count日',
      one: 'この期間で記録のある日：1日',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesSourceRecords => 'ソース：計測記録';

  @override
  String nehirChangesSourcePairDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ソース：共通の日 $count日',
      one: 'ソース：共通の日 1日',
    );
    return '$_temp0';
  }

  @override
  String get nehirChangesConfCounted => '信頼度：記録から集計';

  @override
  String get nehirChangesConfStrong => '信頼度：高';

  @override
  String get nehirChangesConfCandidate => '信頼度：候補';

  @override
  String get nehirChangesRelationLabel => '考えられる関係（因果ではない）';

  @override
  String get nehirChangesNoDiff => '前の期間との比較はまだありません。ここには記録から集計できるものだけが表示されます。';

  @override
  String get nehirChangesEmpty => 'この期間に表示できる記録はありません。記録を追加するとここに表示されます。';

  @override
  String get nehirChangesMismatchLabel => '不整合';

  @override
  String get lifeStringsChatAdd => 'チャットで追加';

  @override
  String get lifeStringsChatReply => 'チャットで返信';

  @override
  String get lifeStringsChatFix => 'チャットで修正';

  @override
  String get lifeStringsChatAsk => 'チャットで質問';

  @override
  String get lifeStringsNotMedical => 'これは医療上のアドバイスではありません。';

  @override
  String get lifeStringsNotInvestment => 'これは投資アドバイスではありません。';

  @override
  String get lifeStringsCorrelationNote =>
      'パターンは相関であり、因果ではありません。診断やアドバイスではなく、注目する価値のあるシグナルです。';

  @override
  String get lifeStringsToday => '今日';

  @override
  String get lifeStringsGoalsLabel => '今日の目標';

  @override
  String get lifeStringsSearch => '検索';

  @override
  String lifeStringsTasksProgress(int pct) {
    return 'タスク完了 $pct%';
  }

  @override
  String get lifeStringsTasksName => '毎日のタスク';

  @override
  String get lifeStringsWaterName => '水分';

  @override
  String get lifeStringsCaloriesIn => '摂取カロリー';

  @override
  String lifeStringsTasksValue(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total',
      one: '$total',
    );
    return '$done / $_temp0 件のタスク';
  }

  @override
  String get lifeStringsRoutines => 'ルーティン';

  @override
  String lifeStringsRoutinesDone(int done, int total) {
    return '$done / $total 完了';
  }

  @override
  String get lifeStringsRoutinesEmpty => 'ルーティンはまだありません。';

  @override
  String get lifeStringsTasksTitle => '今日のタスク';

  @override
  String get lifeStringsDiscover => '見つける';

  @override
  String lifeStringsAreaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0件の分野';
  }

  @override
  String get lifeStringsInsights => 'インサイト';

  @override
  String get lifeStringsPatternsTag => 'パターン';

  @override
  String get lifeStringsInsightTag => 'インサイト';

  @override
  String get lifeStringsSuggestionTag => '提案';

  @override
  String get yasamStringsSections => 'セクション';

  @override
  String get yasamStringsAlignmentBarLabel => '今日の価値観との一致';

  @override
  String get yasamStringsGoalIntroTitle => '目標の設定はこの画面ではできなくなりました';

  @override
  String get yasamStringsGoalIntroBody =>
      'チャットでの目標設定は近日対応予定です。今のところ、この画面には保存した目標が表示されます。';

  @override
  String get yasamStringsGoalSafetyNote =>
      '目標を設定することは、医学的・心理的な評価ではありません。自分を傷つけることを考えている場合は、チャットで相談窓口を案内します。緊急の場合は、お住まいの地域の緊急通報番号に電話してください。';

  @override
  String get yasamStringsGoalsSaved => '保存した目標';

  @override
  String get yasamStringsGoalsNoneSaved => '保存した目標はまだありません。';

  @override
  String get yasamStringsHabitsTitle => 'あなたの習慣';

  @override
  String get yasamStringsHabitsEmpty => '習慣はまだありません。';

  @override
  String yasamStringsStreakDays(int n) {
    return '$n日';
  }

  @override
  String get yasamStringsHabitDoneToday => '今日は完了';

  @override
  String get yasamStringsHabitNotYet => '今日はまだ';

  @override
  String yasamStringsWeekOf(int w) {
    return '第$w週 / 12';
  }

  @override
  String get yasamStringsQpGoals => '目標';

  @override
  String get yasamStringsQpEmptyBody => 'この四半期の計画はありません。';

  @override
  String get yasamStringsQpTimeline => 'マイルストーン';

  @override
  String get yasamStringsQpNoMilestones => 'マイルストーンはまだありません。';

  @override
  String get benStringsSettingsTitle => '自分';

  @override
  String get benStringsForget => '忘れる';

  @override
  String get benStringsAddFact => '追加';

  @override
  String get benStringsSelected => '選択中';

  @override
  String get benStringsProfileSummaryLabel => 'プロフィールの概要';

  @override
  String get benStringsSaving => '保存中';

  @override
  String get benStringsPlanSelected => '選択中';

  @override
  String get benStringsPlanNotSelected => '未選択';

  @override
  String get benStringsLastBackup => '最後のバックアップ';

  @override
  String get benStringsNoBackupYet => 'バックアップはまだありません';

  @override
  String get benStringsOnThisDevice => 'この端末内';

  @override
  String get benStringsDays7 => '7日間';

  @override
  String get benStringsDays30 => '30日間';

  @override
  String get benStringsArchivedSection => 'アーカイブ済み';

  @override
  String get benStringsSupportSection => 'サポート';

  @override
  String get benStringsExportSection => '書き出し';

  @override
  String get benStringsLogsLevelSection => 'レベル';

  @override
  String get benStringsLogsActionsSection => '操作';

  @override
  String get benStringsLogsEntriesSection => 'ログ';

  @override
  String get yasamStringsGratitudeScreenTitle => '感謝日記';

  @override
  String get yasamStringsGratitudeWeekLabel => '直近7日間';

  @override
  String yasamStringsGratitudeNoteCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0件のメモ';
  }

  @override
  String get yasamStringsGratitudeYesterday => '昨日';

  @override
  String get yasamStringsGratitudeEmpty => '感謝のメモはまだありません。';

  @override
  String get yasamStringsMeditationScreenTitle => '瞑想';

  @override
  String get yasamStringsBreathingScreenTitle => '呼吸';

  @override
  String get yasamStringsLifestyleActivitiesTitle => 'ライフスタイル';

  @override
  String get yasamStringsStatusTodo => 'やること';

  @override
  String get yasamStringsStatusInProgress => '進行中';

  @override
  String get yasamStringsStatusCompleted => '完了';

  @override
  String get yasamStringsStatusDropped => '中止';

  @override
  String get yasamStringsJournalNoEntry => '今日の記録はありません。';

  @override
  String get yasamStringsJournalRecent => '最近の記録';

  @override
  String get yasamStringsJournalCaffeine => 'カフェイン（杯）';

  @override
  String get yasamStringsJournalAlcohol => 'アルコール（単位）';

  @override
  String get yasamStringsJournalScreen => '画面を見た時間';

  @override
  String get yasamStringsJournalOutdoor => '屋外で過ごした時間';

  @override
  String get yasamStringsJournalSocial => '人との交流';

  @override
  String get yasamStringsJournalStress => 'ストレスレベル';

  @override
  String get yasamStringsJournalNotes => 'メモ';

  @override
  String yasamStringsMinutesShort(int m) {
    return '$m分';
  }

  @override
  String yasamStringsHoursMinutesShort(int h, int r) {
    return '$h時間$r分';
  }

  @override
  String yasamStringsHoursShort(int h) {
    return '$h時間';
  }

  @override
  String get yasamStringsCharacterScreenTitle => '人柄';

  @override
  String get yasamStringsVisionScreenTitle => 'ビジョン';

  @override
  String get yasamStringsVisionEmpty => 'ビジョンはまだ書かれていません。';

  @override
  String get yasamStringsAreaHealth => '健康';

  @override
  String get yasamStringsAreaWealth => 'お金';

  @override
  String get yasamStringsAreaRelationships => '人間関係';

  @override
  String get yasamStringsAreaGrowth => '成長';

  @override
  String get yasamStringsAreaContribution => '貢献';

  @override
  String get yasamStringsAreaLifestyle => 'ライフスタイル';

  @override
  String get yasamStringsProjectScreenTitle => 'プロジェクト';

  @override
  String get yasamStringsProjectNoSteps => 'ステップはまだありません。';

  @override
  String get yasamStringsProjectSteps => 'ステップ';

  @override
  String get yasamStringsFreedomScreenTitle => '経済的自由の計算';

  @override
  String get yasamStringsTemplatesChatHint => 'チャットでのテンプレート適用は近日対応予定です。';

  @override
  String get financeForecastTitle => '今後30/90日';

  @override
  String get financeForecastRowSub => '記録からの見込み';

  @override
  String get financeForecastRange30 => '30日';

  @override
  String get financeForecastRange90 => '90日';

  @override
  String get financeForecastLoad => 'サブスクリプションと請求';

  @override
  String get financeForecastIncome => '見込みの収入';

  @override
  String get financeForecastVar => '日常支出の見込み';

  @override
  String get financeForecastNet => '差引';

  @override
  String financeForecastSkipped(int count) {
    return '見込みに含めていない記録：$count件（使える日付や周期がありません）';
  }

  @override
  String get financeForecastEmptyTitle => 'まだ見込みを出せるデータがありません';

  @override
  String get financeForecastEmptyBody =>
      '支払日つきのサブスクリプションや収入と、数日分の支出を追加すると、ここに見込みが表示されます。';

  @override
  String get financeForecastDisclaimer =>
      'これは見込みであり、確定ではありません。保存した記録と過去の支出をもとにしています。';

  @override
  String get financeForecastError => '見込みを読み込めませんでした。';

  @override
  String financeForecastRangeLine(String low, String high) {
    return '見込みの幅：$low〜$high';
  }

  @override
  String get financeForecastRangeNote =>
      '過去90日間の日々の支出をもとにした幅です。あくまで見込みなので、実際とは異なることがあります。';

  @override
  String get chatClose => 'チャットを閉じる';

  @override
  String get chatGuide =>
      '今日したことを書く、話す、または写真で伝えると、LifeOS が記録します。記録について質問することもできます。';

  @override
  String get chatHint => 'メッセージ';

  @override
  String get chatHintAiOff => '今書く、あとで処理';

  @override
  String get chatAiOffTitle => '現在 AI はオフです';

  @override
  String get chatAiOffBody => '書いた内容をメモとして保存しました。AI がオンになったら記録に変換し、承認をお願いします。';

  @override
  String chatPending(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '保留中のメモ $_temp0 件';
  }

  @override
  String chatPendingReady(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return 'AI がオンです。保留中のメモ $_temp0 件を記録に変換しますか？';
  }

  @override
  String get chatProcessNow => '今すぐ処理';

  @override
  String get chatAdd => '追加';

  @override
  String get chatPhoto => '写真';

  @override
  String get chatReceipt => 'レシート';

  @override
  String get chatGallery => 'ギャラリー';

  @override
  String get chatPhotoReceived =>
      '写真を受け取りました。画像からの記録の読み取りはまだ接続されていません。内容を書いてくれれば記録します。';

  @override
  String get chatPhotoLost => 'アプリが閉じる前に選んだ写真を保持できませんでした。必要ならもう一度選んでください。';

  @override
  String get chatTemporaryStart => '一時チャットを始める';

  @override
  String get chatTemporaryEnd => '一時チャットを終了';

  @override
  String get chatTemporaryBanner =>
      '一時チャット：終了すると、この端末には何も残りません。自分で保存したものは残りますが、この言葉は残りません。';

  @override
  String get chatTemporaryToPhone => 'あなたの言葉はどこにも送られません：この端末の中だけで読まれます。';

  @override
  String get chatTemporaryToAi =>
      'あなたの言葉は、メッセージごとに同意したときだけオンラインAIに送られます。LifeOSのサーバーはテキストも、その照合用の値（フィンガープリント）も保存しません。1日の上限のために、各リクエストのアカウント、ID、ログインセッション、時刻、種類、プラン、料金表、トークン数での長さ、費用、完了したかどうかだけを記録します。';

  @override
  String get chatTemporaryNotKept =>
      '保存されていません：一時チャットは後のために何も残しません。保存したい場合は通常のチャットでもう一度伝えてください。';

  @override
  String get chatVoiceStart => '音声入力';

  @override
  String get chatVoiceStop => '聞き取りを停止';

  @override
  String get chatSend => '送信';

  @override
  String chatCandidates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 件の記録が見つかりました。承認いただければ保存します：';
  }

  @override
  String get chatApprove => '承認';

  @override
  String get chatFix => '修正';

  @override
  String chatApplied(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '$_temp0 件の記録を保存しました。';
  }

  @override
  String get chatNothingApplied => '何も保存できませんでした。テキストは残してあります。もう一度お試しください。';

  @override
  String get chatFixHint => 'メッセージを修正してもう一度送信してください。';

  @override
  String get chatFixKeptPending => '入力欄にテキストがあります。保留中のメモはそのまま残しました。';

  @override
  String get chatDeleteNote => 'メモを削除';

  @override
  String get chatNoRecords => '記録に変換できませんでした。もう少し詳しく書いてもらえますか？';

  @override
  String get chatThinking => '考え中…';

  @override
  String get chatUnknownRow => '理解できませんでした';

  @override
  String get chatSaveFailed => 'メモを保存できませんでした。テキストは残してあります。もう一度お試しください。';

  @override
  String get chatTwinSkipped => '似た記録がすでにあります。再追加はしませんでした。';

  @override
  String get chatFailedBeforeWrite => '処理できませんでした。何も保存されていません。';

  @override
  String get chatKindWater => '水分';

  @override
  String get chatKindSleep => '睡眠';

  @override
  String get chatKindExpense => '支出';

  @override
  String get chatKindIncome => '収入';

  @override
  String get chatKindMood => '気分';

  @override
  String get chatKindRecord => '記録';

  @override
  String get chatExampleWater => 'drank 500 ml water';

  @override
  String get chatExampleSleep => 'slept 7 hours';

  @override
  String get chatExampleExpense => '食料品 ¥120';

  @override
  String get chatExampleIncome => '¥3000 salary';

  @override
  String get chatExampleMood => 'mood 4';

  @override
  String chatAskAmount(String names, String example) {
    return '記録するには正確な数量が必要です（$names）。何も保存していません。数量を付けて書き直してもらえますか？ 例：$example';
  }

  @override
  String chatRawLine(String raw) {
    return '入力内容：「$raw」';
  }

  @override
  String get chatHedgeNote =>
      '表現があいまいです（否定・過去・未来の可能性）。元のテキストを確認し、正しい場合のみ承認してください。';

  @override
  String chatLabUnitNote(String unit) {
    return '（単位の記載なし。$unit として保存）';
  }

  @override
  String chatLabRow(String marker, String value, String unit, String unitNote) {
    return '検査値：$marker = $value $unit$unitNote';
  }

  @override
  String chatLabAskNoValue(String marker) {
    return '$marker：値の記載なし';
  }

  @override
  String chatLabAskAmbiguous(String marker) {
    return '$marker：数値が不明確です（小数点の区切り？）';
  }

  @override
  String chatLabAskUnit(String marker, String unit) {
    return '$marker：単位が $unit ではありません。単位の換算はしません';
  }

  @override
  String chatAskLab(String parts) {
    return '検査記録には明確な値と単位が必要です。何も保存していません。$parts。例：hemoglobin 13.5 g/dL';
  }

  @override
  String get chatTimingMorning => '朝';

  @override
  String get chatTimingNoon => '昼';

  @override
  String get chatTimingEvening => '夜';

  @override
  String get chatMedKindSupplement => 'サプリメント';

  @override
  String get chatMedKindMedication => '薬';

  @override
  String get chatFreqWeekly => '毎週';

  @override
  String get chatFreqDaily => '毎日';

  @override
  String chatMedRow(
    String kind,
    String name,
    String dose,
    String freq,
    String timing,
  ) {
    return '$kindプラン：$name · $dose · $freq$timing · 開始：今日';
  }

  @override
  String chatMedExists(String name) {
    return '$name はすでにプランにあります。再追加はしませんでした。';
  }

  @override
  String get chatHabitFreqDaily => '毎日';

  @override
  String chatHabitFreqWeekly(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n',
      one: '$n',
    );
    return '週$_temp0日';
  }

  @override
  String chatHabitAddRow(String name, String freq) {
    return '新しい習慣：$name · $freq';
  }

  @override
  String chatHabitExists(String name) {
    return '習慣「$name」はすでにあります。再追加はしませんでした。';
  }

  @override
  String chatHabitDoneRow(String name) {
    return '習慣を達成：$name';
  }

  @override
  String chatHabitAlreadyDone(String name) {
    return '$name は今日すでにチェック済みです。何も書き込んでいません。';
  }

  @override
  String chatGoalRow(String title, String target) {
    return '新しい目標：$title · 目標値：$target · 分野：暮らし';
  }

  @override
  String chatGoalExists(String title) {
    return '目標「$title」はすでにプランにあります。再追加はしませんでした。';
  }

  @override
  String get chatGoalNoPlan =>
      '有効な四半期プランがありません。先に作成してください（例：create 2026 Q4 plan）。何も書き込んでいません。';

  @override
  String get chatGoalPlanFull => '有効なプランにはすでに目標が4件あります。追加はしませんでした。';

  @override
  String chatPlanRow(String title, String range) {
    return '四半期プラン：$title · $range';
  }

  @override
  String chatQuarterRange1(int year) {
    return '$year年1〜3月';
  }

  @override
  String chatQuarterRange2(int year) {
    return '$year年4〜6月';
  }

  @override
  String chatQuarterRange3(int year) {
    return '$year年7〜9月';
  }

  @override
  String chatQuarterRange4(int year) {
    return '$year年10〜12月';
  }

  @override
  String chatPlanExists(String title) {
    return '$title のプラン（または重なるプラン）はすでにあります。再追加はしませんでした。';
  }

  @override
  String chatGratitudeRow(int line, String text) {
    return '感謝日記（今日、$line行目）：$text';
  }

  @override
  String get chatGratitudeFull => '今日の感謝日記にはすでに3行あります。上書きはしませんでした。';

  @override
  String get chatGratitudeExists => 'その行は今日の感謝日記にすでにあります。再追加はしませんでした。';

  @override
  String chatMixedLife(String parts) {
    return '1つのメッセージに複数の項目があります。どれも書き込んでいません。次を別々に送ってください：$parts';
  }

  @override
  String chatAskMedNoDose(String name) {
    return '$name：用量の記載なし';
  }

  @override
  String get chatAskMedNoName => '名前の記載なし';

  @override
  String chatAskMedNoFrequency(String name) {
    return '$name：頻度の記載なし（毎日／毎週）';
  }

  @override
  String get chatAskHabitNoName => '習慣名の記載なし';

  @override
  String chatAskHabitNoWeeklyCount(String name) {
    return '$name：週に何日ですか（1〜7）？';
  }

  @override
  String get chatAskHabitNotFound => 'その名前の習慣が見つかりませんでした';

  @override
  String get chatAskGoalNoName => '目標名の記載なし';

  @override
  String chatAskGoalNoTarget(String name) {
    return '$name：目標値が1つの数値になっていません（例：12冊）';
  }

  @override
  String get chatAskPlanNoQuarter => 'どの四半期ですか？（例：create 2026 Q4 plan）';

  @override
  String get chatAskGratitudeNoText =>
      '感謝の文が書かれていません（例：gratitude: my family is well）';

  @override
  String chatAskLife(String parts) {
    return '情報が不足しています。何も保存していません。$parts。例：add metformin 500 mg every day · add habit: walking';
  }

  @override
  String chatPssIntro(String scale) {
    return 'PSS-10：この1か月を思い出してください。10個の質問をします。それぞれ0〜4の数字か言葉で答えてください（$scale）。中止するには \"cancel\" と書いてください。これは診断や医学的な解釈ではありません。';
  }

  @override
  String chatPssQuestion(int n, String text) {
    return '質問 $n/10：$text';
  }

  @override
  String get chatPssInvalid =>
      '回答として読み取れませんでした。何も保存していません。0〜4の数字か選択肢のいずれかを書いてください。同じ質問をもう一度します。';

  @override
  String get chatPssCancelled => 'PSS-10 を中止しました。何も保存されていません。';

  @override
  String chatPssCardTitle(int total) {
    return 'PSS-10 が完了しました。合計：$total/40。承認いただければ保存します：';
  }

  @override
  String chatPssRow(int n, int answer, String label) {
    return '項目 $n：$answer（$label）';
  }

  @override
  String chatPssTotalRow(int total) {
    return '合計：$total/40（項目4、5、7、8は逆転採点）';
  }

  @override
  String get chatEditKindMed => '薬・サプリメントのプラン';

  @override
  String get chatEditKindHabit => '習慣';

  @override
  String get chatEditKindGoal => '目標';

  @override
  String get chatEditKindGratitude => '感謝の行';

  @override
  String get chatEditKindWater => '水分の記録';

  @override
  String get chatEditKindSleep => '睡眠の記録';

  @override
  String get chatEditKindExpense => '支出の記録';

  @override
  String get chatEditKindIncome => '収入の記録';

  @override
  String get chatEditKindMood => '気分の記録';

  @override
  String get chatEditKindLab => '検査の記録';

  @override
  String get chatEditKindPlan => '四半期プラン';

  @override
  String get chatEditAnyKind => '編集できる記録';

  @override
  String get chatEditBulk =>
      '一括削除はしません。記録を1件ずつ指定するか（例：“delete the last medication”）、設定からすべてのデータを消去してください。何も削除していません。';

  @override
  String get chatEditLastUntracked =>
      '最後に書き込んだ記録は、チャットから削除できない種類です（水分、睡眠、支出、気分、検査など）。他の記録は削除していません。該当の画面から削除してください。何も変更していません。';

  @override
  String get chatEditMulti => '複数の種類が指定されました。どれですか？ 1つだけ指定してください。何も変更していません。';

  @override
  String get chatEditNeedKind =>
      '何を修正しますか？ 種類を書いてください（例：“make the goal 12”、“make the dose 10 mg”）。何も変更していません。';

  @override
  String chatEditUnsupportedDelete(String kind) {
    return 'チャットから$kindは削除できません。複数の場所に書き込まれており、安全に元に戻せないためです。該当の画面から削除してください。何も変更していません。';
  }

  @override
  String chatEditUnsupportedFix(String kind) {
    return 'チャットから$kindは修正できません。複数の場所に書き込まれており、安全に元に戻せないためです。該当の画面から修正してください。何も変更していません。';
  }

  @override
  String chatEditNone(String kind) {
    return 'このセッションでチャットから書き込んだ$kindは見つかりませんでした。何も変更していません。';
  }

  @override
  String chatEditChooseDelete(String list) {
    return '記録が複数あります。どれを削除しますか？ 番号か名前で答えてください（やめるには “cancel”）：\n$list';
  }

  @override
  String chatEditChooseFix(String list) {
    return '記録が複数あります。どれを修正しますか？ 番号か名前で答えてください（やめるには “cancel”）：\n$list';
  }

  @override
  String get chatEditChoiceDropped =>
      '選択を理解できませんでした。何も変更していません。よければもう一度お願いします。';

  @override
  String get chatEditCancelled => 'わかりました、中止しました。何も変更していません。';

  @override
  String get chatEditChanged => 'その記録はすでにないか、その後変更されています。手は加えていません。';

  @override
  String get chatEditHabitHasLogs =>
      'この習慣にはチェック済みの日があり、削除すると元に戻せずそれらも消えます。習慣の画面から削除してください。手は加えていません。';

  @override
  String get chatEditGoalProgress =>
      'この目標には進捗があり、削除するとそれも消えます。目標の画面から削除してください。手は加えていません。';

  @override
  String get chatEditNeedDose =>
      '新しい用量を単位付きで書いてください（例：“make the dose 10 mg”）。何も変更していません。';

  @override
  String get chatEditNeedNumber =>
      '新しい値を1つの数字で書いてください（例：“make the goal 12”）。何も変更していません。';

  @override
  String get chatEditDeleteTitle => 'この記録の削除を確定しますか？ 元に戻せません：';

  @override
  String get chatEditFixTitle => 'この変更を確定しますか？';

  @override
  String get chatConfirmDelete => '削除';

  @override
  String get chatConfirmFix => '変更';

  @override
  String get chatCancelEdit => 'キャンセル';

  @override
  String get chatDeletedOk => '削除しました。';

  @override
  String get chatFixedOk => '変更しました。';

  @override
  String get chatEditNotDone => '変更はありません。記録はすでにないか、その後変更されています。';

  @override
  String chatDelRow(String item) {
    return '削除対象：$item';
  }

  @override
  String get chatHealthDeleteNote =>
      '健康データ：服薬プランから完全に削除されます。これは医学的な助言ではありません。薬をやめる前に医師に相談してください。';

  @override
  String get chatDelTracesRow => 'そこから派生したすべて（日の合計、関連する記録）が一緒に削除されます。元に戻せません。';

  @override
  String get chatEditBlocked =>
      '何も削除していません。同じ記録にあなた自身のメモや要因があります。その画面から削除してください。';

  @override
  String get chatEraseUnfinished => '削除を始めましたが、完了していません。残りは次にアプリを開いたときに続行します。';

  @override
  String get chatEraseNotStarted => '削除を開始できず、何も削除されていません。もう一度お試しください。';

  @override
  String get chatEraseGone => 'この記録はもう存在しないか、その後変更されています。';

  @override
  String chatFixRow(String item, String to) {
    return '変更内容：$item → $to';
  }

  @override
  String get chatLifestyleCatWatch => '映画・ドラマ';

  @override
  String get chatLifestyleCatRead => '本';

  @override
  String get chatLifestyleCatPlay => 'ゲーム';

  @override
  String get chatLifestyleCatHobby => '趣味';

  @override
  String get chatLifestyleStatusDone => '完了';

  @override
  String get chatLifestyleStatusProgress => '進行中';

  @override
  String chatLifestyleRow(String category, String title, String status) {
    return 'ライフスタイル一覧：$category · $title · $status';
  }

  @override
  String chatLifestyleExists(String title) {
    return '「$title」はすでにライフスタイル一覧にあります。重ねて追加していません。';
  }

  @override
  String get chatAskLifestyleTitle =>
      'タイトルを読み取れなかったので、何も保存していません。例：Severanceを観た · Duneを読み始めた · 趣味：チェス';

  @override
  String get chatEditKindLifestyle => 'ライフスタイルの記録';

  @override
  String get chatEditFixLifestyleUnsupported =>
      'ライフスタイルの記録はチャットから修正できません。削除して、正しい内容で追加し直してください。何も変更していません。';

  @override
  String get backupFileUnusable =>
      'このバックアップファイルは使用できませんでした。ファイルをご確認のうえ、もう一度お試しください。';

  @override
  String get fullExportRowTitle => '自分のデータをすべてダウンロード（読める形式）';

  @override
  String get fullExportIntro =>
      'すべてのデータを、シンプルで読めるファイルにまとめた ZIP ファイルを1つ受け取れます。データを読んだり、ほかの場所へ持ち出したりするためのもので、アプリに復元することはできません。';

  @override
  String get fullExportWarning =>
      'このファイルは暗号化されていません。健康や家計のデータが含まれています。保存先や送信先にご注意ください。';

  @override
  String get fullExportButton => 'ファイルを作成して共有';

  @override
  String get fullExportWorking => 'ファイルを準備しています…';

  @override
  String get fullExportError => 'ファイルを作成できませんでした。何も変更されていません。もう一度お試しください。';

  @override
  String get fullExportReadme =>
      'LifeOS - すべてのデータの読める形式のエクスポート\n=============================\nこの ZIP は、データを読んでほかの場所へ持ち出せるように作られた、暗号化されていないシンプルなコピーです。健康と家計の情報が含まれているため、大切に保管してください。\n- manifest.json には、各ファイル、その行数、除外した内容とその理由が記載されています。\n- db/<テーブル>.json：データベースのテーブルごとに1つの JSON 配列。\n- boxes/<ボックス>.json：アプリの保存ボックスごとに、キーと値のペアからなる1つの JSON 配列。\n- 機密情報、鍵、キャッシュ、システム記録は含まれません（manifest を参照）。\n- このファイルはアプリに復元できません。復元には暗号化された移行ファイルをお使いください。\n';

  @override
  String get consentTitle => '許可';

  @override
  String get consentRequiredBadge => 'このリクエストに必要';

  @override
  String get consentAiTitle => 'AIへの送信';

  @override
  String get consentAiBody =>
      'あなたが書いたテキストは、返答の作成や記録への変換のために、LifeOSのサーバー経由でAI事業者へ送信されます。書いた健康情報などの機微な情報が含まれることがあり、米国で処理されます。送信後は取り消せません。';

  @override
  String get consentAiGrant => 'AIへの送信を許可';

  @override
  String get consentAiWithdraw => 'AIの許可を取り消す';

  @override
  String get consentAiReconsent => 'AIの許可をもう一度確認';

  @override
  String get consentHealthTitle => '健康データ';

  @override
  String get consentHealthBody => 'ヘルスプラットフォームのデータをアプリで処理することを許可します。';

  @override
  String get consentHealthGrant => '健康データを許可';

  @override
  String get consentHealthWithdraw => '健康の許可を取り消す';

  @override
  String get consentHealthReconsent => '健康の許可をもう一度確認';

  @override
  String get consentCrashTitle => 'クラッシュレポート';

  @override
  String get consentCrashBody => 'アプリがクラッシュしたとき、個人の内容を含まない技術レポートを送信します。';

  @override
  String get consentCrashGrant => 'クラッシュレポートを許可';

  @override
  String get consentCrashWithdraw => 'クラッシュレポートの許可を取り消す';

  @override
  String get consentCrashReconsent => 'クラッシュレポートの許可をもう一度確認';

  @override
  String get consentExternalTitle => '外部AIのアクセス';

  @override
  String get consentExternalBody => '外部のAIツールが、あなたが選んだ要約にアクセスすることを許可します。';

  @override
  String get consentExternalGrant => '外部アクセスを許可';

  @override
  String get consentExternalWithdraw => '外部アクセスの許可を取り消す';

  @override
  String get consentExternalReconsent => '外部アクセスの許可をもう一度確認';

  @override
  String get consentUsageTitle => '最初の1か月のカウント';

  @override
  String get consentUsageBody =>
      'LifeOSが最初の1か月で役に立っているかを知るために使います。サーバーに送られるのは4つの印だけです：最初に保存した記録と、翌日、7〜13日目、30〜36日目にアプリを再び開いたかどうか（それぞれ始めた週と、サーバーに届いた日つき）。印はアカウントに結び付けられ、最長90日間保管されます。最初の記録をする日までに許可した場合だけカウントされます。内容、金額、健康データは送りません。オフにすると、送られたものは、ログイン中にアプリが次にサーバーへ接続したときに削除され、このアカウントが再びカウントされることはありません。どちらでもアプリは同じように動きます。';

  @override
  String get consentUsageGrant => 'カウントを許可';

  @override
  String get consentUsageWithdraw => 'カウントを停止';

  @override
  String get consentUsageReconsent => 'カウントを再確認';

  @override
  String get consentNotNow => '今はしない';

  @override
  String get consentStatusNotAsked => 'オフ';

  @override
  String get consentStatusGranted => 'オン';

  @override
  String get consentStatusWithdrawn => '取り消し済み';

  @override
  String get consentStatusNeedsReconsent => '文面が変わりました。もう一度確認してください';

  @override
  String get consentStatusOtherAccount => 'このアカウントではオフ';

  @override
  String get consentScopeFinance => 'お金に関するテキスト';

  @override
  String get consentScopeRelationships => '人間関係のメモ';

  @override
  String get consentAiTasksTitle => 'AI機能';

  @override
  String get consentTaskAsk => 'チャット';

  @override
  String get consentTaskJournalExtract => '日記から記録を作成';

  @override
  String get consentTaskMetricsExtract => '測定値から記録を作成';

  @override
  String get consentTaskOpen => 'オン';

  @override
  String get consentTaskClosed => 'オフ';

  @override
  String get consentExtractionNeedsBoth =>
      'この機能には健康とお金の両方の許可が必要です。どちらかが欠けるとオフのままです。';

  @override
  String get consentGrantFinance => 'お金に関するテキストを許可';

  @override
  String get consentGrantRelationships => '人間関係のメモを許可';

  @override
  String get consentOutcomeSignedOut => 'この許可を使うには、先にログインしてください。';

  @override
  String get consentOutcomeStorageFailed => '選択を保存できませんでした。許可はオンになっていません。';

  @override
  String get consentOutcomeServerPending =>
      '保存しましたが、サーバーに届きませんでした。アプリの再起動、再ログイン、またはこの画面を開いたときに再試行します。';

  @override
  String get consentOutcomeWithdrawnUnsaved =>
      '許可はオフにしましたが、記録を保存できませんでした。アプリを再起動したときにもう一度確認してください。';

  @override
  String get privacyConsentCardTitle => '許可';

  @override
  String get privacyConsentCardBody =>
      'LifeOSがAI、健康データ、クラッシュレポート、外部アクセスで何をしてよいかを確認・変更できます。許可は一つずつ別々で、あなたがオンにするまでオフのままです。';

  @override
  String get privacyConsentCardButton => '許可を管理';

  @override
  String get appFailureNetworkWhat => 'オフラインのため、インターネットに接続できませんでした。';

  @override
  String get appFailureNetworkSafe => 'データはこの端末で安全です。';

  @override
  String get appFailureNetworkAction => '接続を確認して、もう一度お試しください。';

  @override
  String get appFailureSessionWhat => 'セッションが終了しました。';

  @override
  String get appFailureSessionSafe => 'ここに保存した内容は失われていません。';

  @override
  String get appFailureSessionAction => '続けるには、もう一度ログインしてください。';

  @override
  String get appFailureRateLimitedWhat => '短時間にリクエストが多すぎます。';

  @override
  String get appFailureRateLimitedSafe => 'データはこの端末で安全です。';

  @override
  String get appFailureRateLimitedAction => '少し待ってから、もう一度お試しください。';

  @override
  String get appFailureConflictWhat => '同じ時間に別の場所でも変更されました。';

  @override
  String get appFailureConflictSafe => '2つのバージョンが競合しました。この端末のバージョンは残っています。';

  @override
  String get appFailureConflictAction => '再読み込みして最新版を確認し、必要なら編集をやり直してください。';

  @override
  String get appFailureOutcomeUnknownWhat => '処理が完了したかどうか確認できませんでした。';

  @override
  String get appFailureOutcomeUnknownSafe => '記録はこの端末に残っています。';

  @override
  String get appFailureOutcomeUnknownAction =>
      'やり直す前に一覧を確認してください。すでに保存されているかもしれません。';

  @override
  String get appFailureStorageWhat => 'この端末の保護されたストレージを読み書きできませんでした。';

  @override
  String get appFailureStorageSafe => '何も削除していません。';

  @override
  String get appFailureStorageAction => '空き容量を確保するかアプリを再起動して、もう一度お試しください。';

  @override
  String get appFailureValidationWhat => '入力内容に正しくないものがあります。';

  @override
  String get appFailureValidationSafe => 'まだ何も保存されておらず、失われたものもありません。';

  @override
  String get appFailureValidationAction => '内容を直して、もう一度お試しください。';

  @override
  String get appFailureUnknownWhat => '予期しない問題が発生しました。';

  @override
  String get appFailureUnknownSafe => '削除されたものはありませんが、直前の変更は保存されていない可能性があります。';

  @override
  String get appFailureUnknownAction => 'アプリを再起動してください。続く場合はサポートにお問い合わせください。';

  @override
  String get consentCardTitle => '許可が必要です';

  @override
  String consentCardBody(String classes) {
    return 'このリクエストには次の分野のデータが含まれます：$classes。送信する前に許可してください。';
  }

  @override
  String get consentCardOpen => '許可を開く';

  @override
  String get consentCardClassNormal => '一般';

  @override
  String get consentCardClassHealth => '健康';

  @override
  String get consentCardClassFinance => 'お金';

  @override
  String get consentCardClassRelationships => '人間関係';

  @override
  String get settingsGroupAccount => 'アカウント';

  @override
  String get settingsGroupMyData => '自分のデータ';

  @override
  String get settingsGroupPrivacyConsent => 'プライバシーと同意';

  @override
  String get settingsGroupAppearanceLanguage => '表示と言語';

  @override
  String get settingsGroupSubscription => 'サブスクリプション';

  @override
  String get nehirTabToday => '今日';

  @override
  String get nehirTabDiscover => '見つける';

  @override
  String get nehirTabInsights => 'インサイト';

  @override
  String get nehirTabMe => '自分';

  @override
  String get nehirZoomLabel => '表示';

  @override
  String get nehirZoomDay => '日';

  @override
  String get nehirZoomWeek => '週';

  @override
  String get nehirZoomMonth => '月';

  @override
  String get nehirTodayButton => '今日';

  @override
  String get nehirGoToDate => '日付へ移動';

  @override
  String get nehirPastInfo => '過去の日：閲覧のみ。完了/スキップは今日だけ使えます。';

  @override
  String get nehirFutureInfo => '未来の日：閲覧のみ。完了/スキップは今日だけ使えます。';

  @override
  String get nehirStatusPlanned => '予定';

  @override
  String get nehirStatusDetected => '検出済み · 確認待ち';

  @override
  String get nehirStatusConfirmed => '確認済み';

  @override
  String get nehirStatusDone => '完了済み';

  @override
  String get nehirStatusDevice => '端末から';

  @override
  String get nehirStatusSkipped => 'スキップ済み';

  @override
  String get nehirStatusPrefix => '状態';

  @override
  String get nehirComplete => '完了';

  @override
  String get nehirSkip => 'スキップ';

  @override
  String get nehirGroupUntimed => '時間指定なし';

  @override
  String get nehirEmptyDay => 'この日の記録はありません';

  @override
  String get nehirEmptyDayHint => 'ルーティンを追加するか記録を確認すると、ここに表示されます。';

  @override
  String get nehirEmptyWeek => '今週の記録はありません';

  @override
  String get nehirLoadError => '記録を読み込めませんでした';

  @override
  String get nehirSourceManual => '手入力';

  @override
  String get nehirSourceImport => 'インポート';

  @override
  String get nehirSourceHealth => 'ヘルスデータ';

  @override
  String get nehirSourceCalendar => 'カレンダー';

  @override
  String get nehirSourcePhoto => '写真';

  @override
  String get nehirSourceAi => 'テキストから解析';

  @override
  String get nehirSourcePrefix => 'ソース';

  @override
  String get nehirRoutineSource => 'ルーティン';

  @override
  String get nehirAreasTitle => '分野';

  @override
  String get nehirAreaFinance => 'お金';

  @override
  String get nehirAreaHealth => '健康';

  @override
  String get nehirAreaEducation => '学びと仕事';

  @override
  String get nehirAreaLife => '暮らし';

  @override
  String get nehirAreaAssets => '資産';

  @override
  String get nehirKindExpense => '支出';

  @override
  String get nehirKindIncome => '収入';

  @override
  String get nehirKindWater => '水分';

  @override
  String get nehirKindSleep => '睡眠';

  @override
  String get nehirKindCaffeine => 'カフェイン';

  @override
  String get nehirKindWorkout => '運動';

  @override
  String get nehirKindSteps => '歩数';

  @override
  String get nehirKindMood => '気分';

  @override
  String get nehirKindBill => '請求書';

  @override
  String get nehirKindAppointment => '予約';

  @override
  String get nehirKindWarranty => '保証';

  @override
  String get nehirKindReceipt => '領収書';

  @override
  String get nehirKindUnknown => '判別できません';

  @override
  String get nehirInputHint => '話すか、たずねてください…';

  @override
  String get nehirSend => '送信';

  @override
  String get nehirNotUnderstood =>
      '理解できませんでした。記録（例：\"450 TL at the market today\"）か質問（例：\"my bills in the next 14 days?\"）を入力してください。';

  @override
  String get nehirOutOfScope => '端末内の記録からは答えられません。確認済みの請求書、予約、保証についてだけたずねられます。';

  @override
  String get nehirClose => '閉じる';

  @override
  String get nehirAnswerSources => '元の記録';

  @override
  String get nehirAskedLabel => 'あなたの質問';

  @override
  String get nehirNoWriteNote => '質問は保存されませんでした。';

  @override
  String nehirPendingTitle(int n) {
    return '確認待ち $n 件';
  }

  @override
  String get nehirPendingNote =>
      '下書きは記録ではありません。確認するまでどの集計にも含まれません。アプリを閉じても残ります。';

  @override
  String get nehirUnderstood => '読み取った内容';

  @override
  String get nehirFieldKind => '種類';

  @override
  String get nehirFieldAmount => '金額';

  @override
  String get nehirFieldDate => '日付';

  @override
  String get nehirDateMissing => '日付は？（未選択）';

  @override
  String get nehirDateAskHint => 'この種類には日付が必要です。修正で選んでください。';

  @override
  String get nehirDateIsSelectedDay => '選択中の日';

  @override
  String get nehirTimeNote => '時刻は別に保存されず、元のテキストに残ります。';

  @override
  String get nehirConfirm => '確認';

  @override
  String get nehirFix => '修正';

  @override
  String get nehirDiscard => '破棄';

  @override
  String get nehirCheckedLabel => '確認しました。正しいです';

  @override
  String get nehirLowConfidence => '信頼度が低めです。金額と日付を確認してください。';

  @override
  String get nehirDetectedNotDone => '検出されただけです。確認するまで記録にはなりません。';

  @override
  String get nehirTwinTitle => '似た記録がすでにあります。';

  @override
  String get nehirTwinAdd => 'それでも追加';

  @override
  String get nehirSavedDuplicate => 'この記録はすでにあるため、書き込みませんでした。';

  @override
  String get nehirRejectedWrite => '保存できませんでした（値が無効）。何も保存されていません。';

  @override
  String get nehirCurrencyMismatch => '通貨がプロフィールと一致しません。何も保存されていません。';

  @override
  String nehirCurrencyUnclear(String button) {
    return '通貨を認識できません（対応：TRY、USD、EUR）。保存されません。$buttonでテキストを変更してください。';
  }

  @override
  String nehirCurrencyMismatchDetail(
    String textCode,
    String button,
    String profileCode,
  ) {
    return 'テキストは $textCode、プロフィールは $profileCode です。単位を変えないと保存されません。$buttonで金額かテキストを変更してください。';
  }

  @override
  String get nehirWriteError => 'エラーが発生したため、記録を取り消しました。';

  @override
  String get nehirSavedOk => '保存しました。';

  @override
  String get nehirFutureMeasureNote =>
      '未来の日には記録できず、予定のみです。実際の支出や測定値は未来の日に保存されません。今日か過去の日を選んでください。';

  @override
  String nehirWillBeSavedOn(String target) {
    return '$target に保存されます。';
  }

  @override
  String get nehirFixTitle => '記録を修正';

  @override
  String get nehirAmountField => '金額 / 値';

  @override
  String get nehirPickDate => '日付を選ぶ';

  @override
  String get nehirSave => '保存';

  @override
  String get nehirInvalidAmount => '有効な数値を入力してください。';

  @override
  String get nehirDetailTitle => '記録の詳細';

  @override
  String get nehirDetailRaw => '元のテキスト';

  @override
  String get nehirDetailConfirmedAt => '確認日時';

  @override
  String get nehirDetailConfidence => '信頼度';

  @override
  String get nehirDetailEdits => '修正履歴';

  @override
  String get nehirDetailNoEdits => '修正なし';

  @override
  String nehirCellRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件',
      one: '1件',
      zero: '記録なし',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfter(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '約$seconds秒後にもう一度お試しください。',
      one: '約$seconds秒後にもう一度お試しください。',
    );
    return '$_temp0';
  }

  @override
  String appFailureRateLimitedActionAfterMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '約$minutes分後にもう一度お試しください。',
      one: '約$minutes分後にもう一度お試しください。',
    );
    return '$_temp0';
  }

  @override
  String onb2WaterCupSemantics(String water, String amount) {
    return '$water、$amount ml';
  }

  @override
  String get smartQuestionTitle => 'ひとつ質問';

  @override
  String smartQuestionShift(String metric) {
    return '今日の「$metric」は、いつもと違って見えます。チャットでメモを追加できます。';
  }

  @override
  String smartQuestionGap(String metric) {
    return '「$metric」はほとんどの日に記録していますが、今日はまだ記録がありません。チャットで追加できます。';
  }

  @override
  String get smartQuestionAnswer => 'チャットを開く';

  @override
  String get smartQuestionDismiss => '今はしない';

  @override
  String smartQuestionDraft(String metric) {
    return '今日の$metric';
  }

  @override
  String get guestMemoryTitle => 'ゲスト領域のメモリーをアカウントに移しますか？';

  @override
  String get guestMemoryWhat =>
      'ログインせずにこの端末を使っていた間に、LifeOSはゲスト領域にメモリーを作りました。記録から作られたメモ、そのつながり、あなたについての情報や分析です。';

  @override
  String guestMemoryCount(int count) {
    return '移せる項目：$count件';
  }

  @override
  String guestMemoryStaying(int count) {
    return 'アカウントに同じ内容についての別の記録があるか、アカウントのメモリーがいっぱいのため、ゲスト領域に残る項目：$count件。';
  }

  @override
  String get guestMemoryToThisAccount => '移動先：このアカウント';

  @override
  String guestMemoryToAccount(String account) {
    return '移動先：$account';
  }

  @override
  String get guestMemoryYesMeans =>
      '移すと、このアカウントだけのものになり、ゲスト領域からはなくなります。元に戻すことはできません。';

  @override
  String guestMemoryNoMeans(String screen) {
    return '分けたままにすると、何も変わりません。あとから設定の「$screen」で移すこともできます。';
  }

  @override
  String get guestMemoryMoneyStays =>
      'お金の記録は、どちらの場合もゲスト領域に残ります。メモリーにあるお金についての情報は、メモリーと一緒に移ります。';

  @override
  String get guestMemoryRecordsHere =>
      'ゲスト領域にプロフィール、日記、健康の記録があった場合、それらはすでにこのアカウントのものです。';

  @override
  String get guestMemoryRecordsStay => 'ゲスト領域のプロフィール、日記、健康の記録は、ゲスト領域に残ります。';

  @override
  String get guestMemoryKeep => '分けたままにする';

  @override
  String get guestMemoryMove => 'アカウントに移す';

  @override
  String get guestMemoryMoved => 'ゲスト領域のメモリーをアカウントに移しました。';

  @override
  String get guestMemoryUnfinished => '移動はまだ終わっていません。LifeOSが自動で完了します。';

  @override
  String get guestMemoryNotMoved => '何も移されていません。設定からもう一度試せます。';

  @override
  String get guestMemoryCardTitle => 'ゲスト領域のメモリー';

  @override
  String pw2TermsPricePeriod(String price) {
    return '月額$price';
  }

  @override
  String get pw2TermsRenewal => '解約するまで毎月自動更新されます。';

  @override
  String get pw2TermsTrialEnd =>
      'ストアで無料トライアルが提供される場合、期限までに解約しないと、終了時に有料の月額サブスクリプションに移行します。App Storeでは終了の24時間前まで、Google Playでは終了前に解約してください。';

  @override
  String get pw2TermsCancel =>
      'App StoreまたはGoogle Playの「サブスクリプション」からいつでも解約できます。アプリを削除しても解約にはなりません。';

  @override
  String get pw2TermsImmediateStart =>
      '購入すると、Premiumをすぐに開始するよう依頼したことになります。法令に定めがある場合、その後は契約撤回の権利を行使できなくなることがあります。強行法規上の権利は影響を受けません。';

  @override
  String aiDailyLimitNote(int count) {
    return 'AIへのリクエストは1日に最大$count回までです。';
  }

  @override
  String get rk1Title => '復元コード';

  @override
  String get rk1Why => 'このコードがあれば、古い端末が手元になくても、同期したデータを新しい端末で開けます。';

  @override
  String get rk1Keep =>
      'コードを紙に書き、端末とは別の場所に保管してください。この端末がなくても開けるパスワード管理アプリでもかまいません。';

  @override
  String get rk1Avoid =>
      'スクリーンショットを撮ったり、この端末のメモに保存したり、誰かに送ったりしないでください。当社の担当者がこのコードをお尋ねすることは決してありません。';

  @override
  String get rk1Lost =>
      'コードをなくしても、お使いの端末のどれかでまだデータを開ける場合は、そこで新しいコードを作成してください。そのような端末もない場合、同期したデータは誰にも開けません。私たちにも開けません。';

  @override
  String get rk1Seen =>
      '古いコードを誰かに見られた可能性があります。この新しいコードが古いコードに代わります。今後同期するデータは、古いコードでは開けません。少なくとも1週間は、古いコードとアカウントへのログインがそろうと、今日より前に同期したデータをまだ開けます。ログイン情報は安全に守ってください。ほかのスマートフォンはログアウトされ、もう一度承認するまで同期を停止します。すでに誰かがコピーしたデータは取り戻せません。';

  @override
  String get rk1Confirm => '正しく書き留めたか確認するため、コードをもう一度入力してください。';

  @override
  String get rk1Invalid => '復元コードではないようです。確認して、もう一度お試しください。';

  @override
  String get rk1Newer =>
      'このコードはより新しいバージョンの LifeOS で作成されました。この端末のアプリを更新して、もう一度お試しください。';

  @override
  String get syncNeedsPairing =>
      'このアカウントには暗号化されたデータがすでにあります。このスマートフォンで開くには、すでに同期しているスマートフォンでこのスマートフォンを承認するか、復元コードを入力してください。何も変更・送信されていません。';

  @override
  String get syncRootConflict =>
      'このスマートフォンはアカウントとは別のキーを持っています。何も上書きされないよう同期を停止しました。このスマートフォンのデータはそのまま残ります。';

  @override
  String get pairingCompareTitle => '新しいスマートフォンを追加しますか？';

  @override
  String pairingCompareBody(Object code, Object device) {
    return '「$device」が同期データを開こうとしています。そのスマートフォンにも同じコードが表示されている場合だけ許可してください：$code';
  }

  @override
  String get pairingRefusedUsed => 'このリクエストはすでに使用されています。新しいスマートフォンでやり直してください。';

  @override
  String get pairingRefusedExpired => 'このリクエストは期限切れです。新しいスマートフォンでやり直してください。';

  @override
  String get pairingRefusedChanged =>
      'このリクエストの内容が変わったため、何も共有されていません。新しいスマートフォンでやり直してください。';

  @override
  String get pairingRefusedForeign => 'このリクエストは別のアカウントのものです。';

  @override
  String get pairingRefusedRepeated => 'このスマートフォンはすでに同期データにアクセスできます。';

  @override
  String get pairingRefusedNotConfirmed => 'コードが確認されなかったため、何も共有されていません。';

  @override
  String get aiSourceFieldAmount => '金額';

  @override
  String get aiSourceFieldCurrency => '通貨';

  @override
  String get aiSourceFieldUnit => '単位';

  @override
  String get aiSourceFieldType => '種類';

  @override
  String get aiSourceFieldPerson => '人';

  @override
  String get aiSourceFieldDay => '日付';

  @override
  String get aiSourceFieldTime => '時刻';

  @override
  String aiSourceNotInText(String field) {
    return '$field：あなたの文章にありません';
  }

  @override
  String aiSourceConfirm(String field, String value) {
    return '$fieldを確認：$value';
  }

  @override
  String get aiSourceRefused => '保存しません：この部分はアシスタントへの指示です';

  @override
  String get routePlanNotSaved => '予定のようなので、何も保存していません。実際に起きたら、もう一度入力してください。';

  @override
  String get routeNegationNotSaved => '起きなかったとのことなので、何も保存していません。';

  @override
  String get routeChangeAsk =>
      '前の記録を変えるには、その記録を開いて修正または削除してください。新しい記録は保存していません。';

  @override
  String get routeQuestionOffline => 'AIがオフの間は質問に答えられません。質問からは何も保存していません。';

  @override
  String get storyWorkoutCardio => '有酸素運動';

  @override
  String get storyWorkoutStretch => 'ストレッチ';

  @override
  String get storyWorkoutStrength => '筋力トレーニング';

  @override
  String get storyWorkoutOther => 'その他の運動';

  @override
  String get storyMealBreakfast => '朝食';

  @override
  String get storyMealLunch => '昼食';

  @override
  String get storyMealDinner => '夕食';

  @override
  String get storyMealSnack => '間食';

  @override
  String get storyBodyWeight => '体重';

  @override
  String get storyBodyFat => '体脂肪率';

  @override
  String get storyBodyWaist => 'ウエスト';

  @override
  String get storyBodyHips => 'ヒップ';

  @override
  String get storyBodyChest => '胸囲';

  @override
  String get storyBodyNeck => '首回り';

  @override
  String get storyVitalsPulse => '脈拍';

  @override
  String get storyVitalsRestingPulse => '安静時脈拍';

  @override
  String get storyVitalsPressure => '血圧';

  @override
  String get srcStateNotConnected => '未接続';

  @override
  String get srcStateReading => '読み込み中…';

  @override
  String get srcStateOk => '読み込み済み';

  @override
  String get srcStatePartial => '一部のみ読み込み：許可されていない種類があります';

  @override
  String get srcStateRefused => 'アクセスが拒否されました';

  @override
  String get srcStateRevoked => 'アクセスが取り消されました';

  @override
  String get srcStateCancelled => 'キャンセルしました';

  @override
  String get srcStateError => '読み込めませんでした';

  @override
  String get srcStatePaused => '一時停止中';

  @override
  String get srcNeverRead => 'まだ読み込んでいません';

  @override
  String srcLastRead(String time) {
    return '最終読み込み：$time';
  }

  @override
  String srcCounts(int newCount, int known, int conflicts, int rejects) {
    return '新規 $newCount · 保存済み $known · 確認が必要 $conflicts · 読めなかった $rejects';
  }

  @override
  String srcUndone(int count) {
    return 'あなたが取り消した数：$count';
  }

  @override
  String get srcReadNow => '今すぐ読み込む';

  @override
  String get srcPause => '一時停止';

  @override
  String get srcForget => '忘れる';

  @override
  String get storyTrackerExists => 'この名前の測定はすでにあります。新しく追加されるものはありません。';

  @override
  String get storyTrackerUnitDiffers => 'この名前の測定は別の単位を使っています。単位を確認してください。';

  @override
  String get storyTrackerUnchecked => '今は測定を読み込めなかったため、これはまだ追加できません。';

  @override
  String get storyTrackerLimit => '有効な測定の数に達しました。別の測定を追加するには、1つをアーカイブしてください。';

  @override
  String storyBubbleExample(String text) {
    return '例（何も保存されません）：$text';
  }

  @override
  String get storyBubbleClose => '提案を閉じる';

  @override
  String get storyOriginTitle => 'あなたの言葉から';

  @override
  String get storyOriginSaid => 'あなたの言葉のまま';

  @override
  String get storyOriginFromSource => '連携したソースから';

  @override
  String get storyOriginInferred => '一部の値はアプリが補いました';

  @override
  String get storyOriginComputed => 'アプリが他の記録から作成しました';

  @override
  String get storyOriginUnconfirmed => '確認なしで保存されました';

  @override
  String get storyRoutineStateDone => '完了';

  @override
  String get storyRoutineStateSkipped => 'スキップ';

  @override
  String get storyRoutineFreqDaily => '毎日';

  @override
  String get storyRoutineFreqWeekdays => '平日';

  @override
  String get storyRoutineFreqDays => '特定の曜日';

  @override
  String get storyRoutineMinutesRange => '分は1〜1440の整数にしてください。';

  @override
  String get storyRoutineTimeNotATime => '時刻として読めません。';

  @override
  String get storyRoutineDaysAsked => 'どの曜日ですか？';

  @override
  String get storyRoutineWhich => 'どのルーティンですか？あなたのルーティンにこの言葉と合うものはありません。';

  @override
  String get stripSave => '保存';

  @override
  String get stripDrop => '破棄';

  @override
  String get stripFix => '修正';

  @override
  String get stripUndo => '元に戻す';

  @override
  String get stripSaveAgain => 'もう一度保存';

  @override
  String get stripSaved => '保存しました';

  @override
  String get stripSavedWithoutAsking => '確認せずに保存しました';

  @override
  String get stripDropped => '破棄しました。何も保存していません';

  @override
  String get stripUndone => '元に戻しました';

  @override
  String get stripRefused => '保存していません：これらの値はあなたの言葉ではなく指示から来ています。';

  @override
  String get stripFailed => 'まだ保存されていません。もう一度お試しください。二重に保存されることはありません。';

  @override
  String get stripAsked => '未入力';

  @override
  String stripCheckField(String field) {
    return '$fieldを確認してください';
  }

  @override
  String stripOtherReading(int n, int m) {
    return '別の読み方（$n/$m）';
  }

  @override
  String stripAlreadySaved(String summary) {
    return '保存済み：$summary';
  }

  @override
  String get stripKeepExisting => '保存済みを残す';

  @override
  String get stripKeepBoth => '両方残す';

  @override
  String get stripReplace => '置き換える';

  @override
  String get stripCurrencyUnclear => '通貨がはっきりしないため、保存していません。';

  @override
  String stripFromSource(String source) {
    return '$sourceから';
  }

  @override
  String get stripNoteDuplicate => 'すでに一度保存済みです。新たには保存していません。';

  @override
  String get stripNoteForeignOwner => '別のアカウントが開いています。何も変更していません。';

  @override
  String get stripNoteNoGate => 'この端末ではここからの保存はまだ準備できていません。何も保存していません。';

  @override
  String get stripNoteInterfered => '保存後にこの記録が変更されました。元に戻していません。';

  @override
  String get stripNoteExpired => 'ここで元に戻すには遅すぎます。';

  @override
  String get stripNoteRejected => '無効な値があります。何も保存していません。';

  @override
  String get stripNoteNotUnderstood => '理解できませんでした。何も保存していません。';

  @override
  String get stripKindExpense => '支出';

  @override
  String get stripKindMeasure => '測定';

  @override
  String get stripKindPerson => '人物';

  @override
  String get stripFieldPersonName => '名前';

  @override
  String get stripFieldPersonCard => 'どの人ですか？';

  @override
  String get stripPersonNew => '新しい人';

  @override
  String get stripFieldAmount => '金額';

  @override
  String get stripFieldDay => '日付';

  @override
  String get stripFieldTime => '時刻';

  @override
  String get stripFieldValue => '値';

  @override
  String get stripFieldNote => 'メモ';

  @override
  String get stripCurrency => '通貨';

  @override
  String get stripInvalid => '有効な値ではありません。';

  @override
  String get stripFixCancel => 'キャンセル';

  @override
  String get stripFixDone => '完了';

  @override
  String chatUndone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '元に戻しました：$n件の記録を取り消しました。',
      one: '元に戻しました：1件の記録を取り消しました。',
    );
    return '$_temp0';
  }

  @override
  String get chatSendNoteAgain => 'もう一度送る';

  @override
  String chatPendingMaybeSaved(String text) {
    return 'このメモは保存済みかもしれません（保存中にアプリが閉じました）：「$text」。確認してから、もう一度送るか削除してください。';
  }

  @override
  String get stripKeepSeparately => '別々に残す';

  @override
  String storyFinanceRuleTitle(String pattern, String category) {
    return 'ルール：$pattern → $category';
  }

  @override
  String storyFinanceRulePreview(int matching, int already) {
    return 'この語を含む保存済みの取引：$matching件。すでにこのカテゴリ：$already件。';
  }

  @override
  String storyFinanceRuleReview(int count) {
    return '別のカテゴリにあり、確認のためそのままのもの：$count件';
  }

  @override
  String get storyFinanceRuleNewOnly => 'このカテゴリは新しい取引だけに付きます。保存済みのものは変わりません。';

  @override
  String get storyFinanceRuleNoPreview => 'まだ保存されていません。先にこのルールのプレビューを見てください。';

  @override
  String get storyFinanceRuleConflict =>
      'この語はすでに別のカテゴリに振り分けられています。先にルールを一つにしてください。';

  @override
  String get storyFinanceRuleTooGeneral =>
      '店名かメモの語を指定してください。すべての取引に当てはまるルールは作りません。';

  @override
  String storyBudgetTitle(String category, String amount) {
    return '予算：$category · 月$amount';
  }

  @override
  String get storyBudgetLimitOnly => '保存されるのは上限だけです。支出はあなたの記録から数えます。';

  @override
  String get storyBudgetMonthOnly => '予算は月ごとです。月の金額を入力してください。自動で換算はしません。';

  @override
  String storyBudgetExists(String category) {
    return '$categoryにはすでに予算があります。置き換えるか、そのままにしてください。2つ目は作りません。';
  }

  @override
  String storyFinanceGoalTitle(String name, String amount) {
    return '貯金目標：$name · $amount';
  }

  @override
  String get storyFinanceGoalApart => '人生の目標ではなく、お金の目標に保存されます。';

  @override
  String storyFinanceGoalCurrencyKept(String currency) {
    return 'この目標は$currencyで管理されています。別の通貨での変更は行われず、換算もされません。';
  }

  @override
  String storyFinanceGoalExists(String name) {
    return '$nameにはすでに貯金目標があります。置き換えるか、そのままにしてください。2つ目は作られません。';
  }

  @override
  String get storyCategoryExists => 'この名前のカテゴリはすでにあります。新しく追加されるものはありません。';

  @override
  String get storyCategoryUnchecked => '今はカテゴリを読み込めなかったため、これはまだ追加できません。';

  @override
  String get storyCategoryLimit =>
      '有効なカテゴリの数に達しました。別のカテゴリを追加するには、1つをアーカイブしてください。';

  @override
  String get storyPlanCategoryNotFound =>
      'この名前のカテゴリはありません。プランは既存のカテゴリにのみ追加されます。';

  @override
  String get storyPlanUnchecked => '今はカテゴリとプランを読み込めなかったため、このプランはまだ追加できません。';

  @override
  String get storyPlanExists => 'このプランはすでにあります。新しく追加されるものはありません。';

  @override
  String get settingsDeleteNotDoneTitle => 'アカウントの削除を確認できませんでした';

  @override
  String get settingsDeleteNotDoneBody =>
      'サーバーでの削除に失敗したか、確認できませんでした。このスマートフォンの記録は消去されていません。外部データサービス用にご自身で入力したキーだけが削除されたので、使用する場合は再度追加してください。サーバー上のアカウントとそのデータも、おそらくまだ残っています。ただし、接続が切れる前、または応答が届く前に、サーバーがすでにその全部または一部を削除していた場合は除きます。しばらくしてからもう一度お試しください。それでも失敗する場合は、サポートまでご連絡ください。';

  @override
  String get settingsDeleteUnconfirmedSnack =>
      '削除を確認できませんでした。このスマートフォンのデータは残ります。当社のサーバーが削除を確認するまで何も消去されず、このアカウントにサインインしたままであれば、次にアプリを起動したときにもう一度確認します。もう一度お試しください。外部データサービス用にご自身で入力したキーは、すでに削除されている場合があります。';

  @override
  String get ageGateEraseGuestData => 'このスマートフォンのデータを消去';

  @override
  String get guestEraseDialogTitle => 'このスマートフォンのデータを消去';

  @override
  String get guestEraseDialogIntro =>
      'ログインしていません。アカウントをお持ちの場合、アカウントは残ります。アカウントを削除するには、先にログインしてください。記録はこのスマートフォンにのみあります。記録を消去すると：';

  @override
  String get guestEraseDialogBulletRecords =>
      '• このスマートフォンのアプリ内の記録と、外部データサービス用にご自身で入力したキーが消去されます。';

  @override
  String get guestEraseDialogBulletBackups =>
      '• このスマートフォン上のアプリ自身のバックアップも消去される場合があります。';

  @override
  String get guestEraseButton => '消去';

  @override
  String get guestErasedSnack => 'このスマートフォンの記録を消去しました。';

  @override
  String get guestEraseFailedSnack =>
      '消去が完了しませんでした。データの一部はすでに消えている可能性があります。もう一度お試しください。';

  @override
  String get settingsDeleteOtherAccountNow =>
      '現在は別のアカウントでログインしているため、削除は続行されませんでした。';

  @override
  String get settingsDeleteStoppedBody =>
      'アカウントはサーバーから削除されました。ただし、このスマートフォンの記録の消去は完了していません。読み取れない記録がある可能性があります。まずもう一度お試しください。それでも止まる場合は、このスマートフォンにあるアプリのデータをすべて消去できます。';

  @override
  String get settingsEraseEverythingButton => 'このスマートフォンのすべてを消去';

  @override
  String get settingsEraseEverythingIntro =>
      'アプリがこのスマートフォンに保存しているものがすべて消去され、アプリはセットアップからやり直しになります。スマートフォンのほかのものには影響しません。';

  @override
  String get settingsEraseEverythingOthers =>
      '• ゲスト領域と、このスマートフォンで使われているほかのアカウントの記録がある場合は、それらも消去されます。このスマートフォンにしかない記録は元に戻せません。';

  @override
  String storySubscriptionTitle(String name, String amount, String period) {
    return 'サブスクリプション：$name · $amount / $period';
  }

  @override
  String get storySubscriptionRenewal => '予定されている更新で、支払いではありません。支出には数えません。';

  @override
  String storySubscriptionExists(String name) {
    return '$name はすでに保存されています。金額と日付を置き換えるか、そのままにしてください。2件目は作られません。';
  }

  @override
  String get storySubscriptionNoDay => '請求日は言われていません。入力するまで空のままです。';

  @override
  String storyPortfolioTitle(String name, String quantity) {
    return '保有資産：$name · $quantity';
  }

  @override
  String get storyPortfolioToldValue => 'これはあなたが伝えた金額です。LifeOS は市場価格を調べません。';

  @override
  String storyPortfolioOtherCurrency(String currency) {
    return 'ポートフォリオは $currency で管理されています。金額は $currency で入力してください。換算はしません。';
  }

  @override
  String storyPortfolioExists(String name) {
    return '$name はすでにポートフォリオにあります。伝えた内容で置き換えるか、そのままにしてください。2つ目は作成されません。';
  }

  @override
  String storyAssetThingTitle(String name) {
    return '新しい持ち物：$name';
  }

  @override
  String storyAssetWarrantyTitle(String name, String date) {
    return '$name の保証は $date まで';
  }

  @override
  String storyAssetReminderTitle(String name, String due) {
    return '$name のリマインダー：$due';
  }

  @override
  String get storyAssetChooseThing => 'どの持ち物ですか？選ぶまで何も保存されません。';

  @override
  String get storyAssetNoThing => '合う持ち物がありません。先に持ち物を追加してください。何も保存されていません。';

  @override
  String storyAssetOneReminder(String name) {
    return '$name にはこのリマインダーがすでにあります。日付を置き換えるか、そのままにしてください。2つ目は作成されません。';
  }

  @override
  String get storyStudyTypeCourse => '講座';

  @override
  String get storyStudyTypeBook => '本';

  @override
  String get storyStudyNameTooLong => '名前が長すぎます。80文字以内にしてください。';

  @override
  String get srcErrSignRule => 'この明細で出金がどう表されているか選んでください：マイナスかプラスか。';

  @override
  String get srcErrCurrency => 'この明細の通貨を選んでください。';

  @override
  String get srcErrEncrypted => 'このファイルはパスワードで保護されています。何も読み込んでいません。';

  @override
  String get srcErrNotStatement => 'このファイルは明細として読み込めませんでした。何も変わっていません。';

  @override
  String get srcErrNoTextPdf => 'このPDFにはテキストがなく、スキャン画像のようです。何も読み込んでいません。';

  @override
  String get srcErrTooLarge => 'このファイルは大きすぎます。何も読み込んでいません。';

  @override
  String get srcErrAccount => 'この明細がどの口座のものか選んでください。';

  @override
  String get srcErrDateOrder => 'この明細の日付の書き方を選んでください：日が先か月が先か。';

  @override
  String get storyTaskStateOpen => 'やること';

  @override
  String get storyTaskStateDone => '完了';

  @override
  String get storyTaskDayPast => 'この日は書いた日より前です。その日かそれ以降の日を選んでください。';

  @override
  String get storyTaskDayWeek => 'この日は指定した週に含まれていません。その週の日を選んでください。';

  @override
  String get storyTaskCloseOnly => '未完了のタスクのどれかを完了する場合にのみ保存されます。';

  @override
  String get recordsPdfButton => '読みやすいPDFを作成';

  @override
  String get recordsPdfHint =>
      'または、すべての記録を1つのPDFで受け取り、読んだり印刷したりできます。種類と日ごとにまとめられ、無料で、暗号化されていません。PDFの見出しは英語で、日本語の文字は表示されないことがあります。ZIPエクスポートにはすべてがそのまま入っています。';

  @override
  String get recordsPdfExportRow => 'すべての記録の読みやすいPDF（無料）';

  @override
  String get recordsPdfTitle => '私の記録';

  @override
  String get recordsPdfFileIntro =>
      'このファイルにはLifeOSのあなた自身の記録が入っています。暗号化されていないので、安全な場所に保管してください。';

  @override
  String recordsPdfCreatedOn(String date) {
    return '作成日 $date';
  }

  @override
  String get recordsPdfContents => '目次';

  @override
  String recordsPdfRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の記録',
      one: '$count件の記録',
    );
    return '$_temp0';
  }

  @override
  String get recordsPdfGroupProfile => 'プロフィール';

  @override
  String get recordsPdfGroupToday => '日々、メモ、まとめ';

  @override
  String get recordsPdfGroupRoutines => 'ルーティンと習慣';

  @override
  String get recordsPdfGroupGoals => '目標';

  @override
  String get recordsPdfGroupHealth => '健康';

  @override
  String get recordsPdfGroupNutrition => '栄養';

  @override
  String get recordsPdfGroupEducation => '学習';

  @override
  String get recordsPdfGroupFinance => 'お金';

  @override
  String get recordsPdfGroupBelongings => '持ち物と乗り物';

  @override
  String get recordsPdfGroupMemory => 'メモリー';

  @override
  String get recordsPdfGroupRecords => '記録';

  @override
  String get recordsPdfGroupSettings => '設定';

  @override
  String get recordsPdfGroupHistory => '履歴と保存されたコピー';

  @override
  String get recordsPdfGroupOther => 'その他の記録';

  @override
  String get recordsPdfNoDate => '日付なし';

  @override
  String get recordsPdfDeleted => '削除済み';

  @override
  String get recordsPdfNotInFile => 'このファイルにはありません';

  @override
  String get recordsPdfBinary => 'ファイルの内容（ZIPエクスポートにあります）';

  @override
  String get recordsPdfUnreadableValue => '読み取れませんでした（ZIPエクスポートにあります）';

  @override
  String get recordsPdfUnmapped => 'これらの種類にはまだ場所がありません。記録は「その他の記録」にあります：';

  @override
  String get recordsPdfIncomplete => 'これらの種類は読み取れず、このファイルにはありません：';

  @override
  String get recordsPdfYes => 'はい';

  @override
  String get recordsPdfNo => 'いいえ';

  @override
  String get recordsPdfScriptNote =>
      '一部のテキストはこのPDFで描画できない文字を使っています。読みやすいZIPエクスポートにはそのまま入っています。';

  @override
  String searchTabRecords(int count) {
    return '履歴（$count）';
  }

  @override
  String get searchReadyTitle => 'すぐに使える表示';

  @override
  String get searchReadyWeek => '過去7日間';

  @override
  String get searchReadyMoney => '家計、過去30日間';

  @override
  String get searchReadyHealth => '健康、過去7日間';

  @override
  String get searchRecordGone => 'この記録はもう表示できません。';

  @override
  String get searchRecordRelated => '関連する記録';

  @override
  String get searchRecordOpenPlace => '保存されている場所で開く';

  @override
  String searchAnswerTotal(String amount) {
    return 'これらの記録の合計：$amount';
  }

  @override
  String get storyHistoryOpen => 'あなたの言葉から保存したもの';

  @override
  String get storyHistoryTitle => 'あなたの言葉から保存したもの';

  @override
  String get storyHistoryEmpty => 'あなたの言葉から保存したものはまだありません。';

  @override
  String get storyHistorySaved => '保存済み';

  @override
  String get storyHistoryChanged => '修正済み';

  @override
  String get storyHistoryDeleted => '削除済み';

  @override
  String get storyHistoryCorrect => '修正';

  @override
  String get storyHistoryDeleteAsk => 'この記録を削除しますか？直後なら元に戻せます。';

  @override
  String get storyHistoryDone => '完了';

  @override
  String get storyHistoryNotDone => '変更できませんでした。何も保存されていません。';

  @override
  String get storyHistoryUndoLate => 'その後また変更されています。何も元に戻していません。';

  @override
  String get storyHistoryAmount => '金額';

  @override
  String get storyHistoryNote => 'メモ';

  @override
  String get storyHistoryWords => 'または修正内容を書く';

  @override
  String get storyHistoryValueOther => 'ほかにも保存された項目があります';

  @override
  String get sickDayMark => '今日は体調が悪い';

  @override
  String get sickDayMarked => '今日を体調不良の日にしました。';

  @override
  String get sickDayUnmark => '印を外す';

  @override
  String get sickDayAsk => 'この中で延期したいものはありますか？ あなたが答えるまで何も動きません。';

  @override
  String get sickDayHow => 'タスクとプログラムは明日に移ります。ルーティンは今日だけお休みします。';

  @override
  String get sickDayPutOff => '選んだものを延期';

  @override
  String get sickDayKeep => 'すべてそのまま';

  @override
  String sickDayCount(int count) {
    return '今日延期した数：$count';
  }

  @override
  String get sickDayNotAll => 'すべては延期できませんでした。残りはここに表示されています。';

  @override
  String get storyTasksOpen => 'やること';

  @override
  String get storyTasksDone => '今日やったこと';

  @override
  String get storyTasksLater => '後日';

  @override
  String get assistantSaveSettingTitle => 'Siriで保存';

  @override
  String get assistantSaveSettingSub =>
      'Siriに話した言葉はチャット欄に入ります。あなたの確認なしに保存されることはありません。';

  @override
  String get assistantMemorySettingTitle => 'Siriでメモリーに質問';

  @override
  String get assistantMemorySettingSub =>
      '質問を入れてアプリを開きます。答えはあなた自身の記録だけから出典つきで示され、ロック中は表示されません。';

  @override
  String get periodAiAsk => 'AIにハイライトを選ばせる';

  @override
  String get periodAiLabel => 'AIが選択 · 数値はすべて記録から計算';

  @override
  String get periodAiNothing => '根拠とともに示せるものはありません。';

  @override
  String periodAiCount(String label, String value) {
    return '$label、記録数：$value';
  }

  @override
  String periodAiSum(String label, String value) {
    return '$label：合計 $value';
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
      other: '$count件の記録',
      one: '1件の記録',
    );
    return '出典：$_temp0';
  }

  @override
  String get lifeTextFinTransactions => '取引';

  @override
  String get lifeTextFinUpcomingTitle => '今後の支払い';

  @override
  String get lifeTextFinTxDetailTitle => '取引';

  @override
  String get lifeTextFinLoadError => '読み込めませんでした。';

  @override
  String get lifeTextFinSectionsLabel => 'セクション';

  @override
  String get lifeTextFinRulesRow => 'カテゴリルール';

  @override
  String get lifeTextFinCashflowRow => 'キャッシュフロー';

  @override
  String get lifeTextFinRemaining => '残り';

  @override
  String get lifeTextFinOver => '超過';

  @override
  String lifeTextFinMonthRemaining(String month) {
    return '$month · 残り';
  }

  @override
  String get lifeTextFinLastMonthSameDay => '先月の同じ日';

  @override
  String lifeTextFinLessThanLast(String amount) {
    return '↓ ここまでで先月より $amount 少ない';
  }

  @override
  String lifeTextFinMoreThanLast(String amount) {
    return '↑ ここまでで先月より $amount 多い';
  }

  @override
  String get lifeTextFinNoMonthActivity => '今月はまだ動きがありません。';

  @override
  String get lifeTextFinDueTitle => '期日到来';

  @override
  String lifeTextFinDueLogged(String title) {
    return '$title を記録しました。';
  }

  @override
  String get lifeTextFinGoalsSection => '貯蓄と投資の目標';

  @override
  String get lifeTextFinNoGoals => 'まだ目標がありません。';

  @override
  String lifeTextFinLastMonthHeader(String month, String total) {
    return '先月 · $month · $total';
  }

  @override
  String get lifeTextFinReflectTag => '週末のふり返り';

  @override
  String lifeTextFinReflectText(String total, String top) {
    return '今週は $total を使い、最も多かったのは $top です。';
  }

  @override
  String get lifeTextFinYesterday => '昨日';

  @override
  String get lifeTextFinNoTxToday => '今日はまだ取引がありません。';

  @override
  String lifeTextFinUpcomingHeader(String total) {
    return '今後の支払い · $total';
  }

  @override
  String get lifeTextFinNoUpcoming => '今月は今後の支払いがありません。';

  @override
  String lifeTextFinRemainingPayments(String month) {
    return '$month · 残りの支払い';
  }

  @override
  String lifeTextFinPaymentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 件の支払い',
      one: '1 件の支払い',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinDueGroup => '期日到来';

  @override
  String get lifeTextFinNoPayments => 'まだ支払いがありません。';

  @override
  String lifeTextFinMonthRange(String month, int from, int to) {
    return '$month · $from～$to';
  }

  @override
  String lifeTextFinNetLine(String income, String rest) {
    return '収入 $income · 残り $rest';
  }

  @override
  String get lifeTextFinNoTxMonth => '今月はまだ取引がありません。';

  @override
  String get lifeTextFinBudgetImpact => '予算への影響';

  @override
  String lifeTextFinBudgetLeft(String amount) {
    return '今月はあと $amount';
  }

  @override
  String lifeTextFinBudgetOverBy(String amount) {
    return '$amount 超過';
  }

  @override
  String lifeTextFinBudgetMonth(String month) {
    return '$monthの予算';
  }

  @override
  String lifeTextFinBudgetOfLimit(String limit) {
    return '上限 $limit';
  }

  @override
  String lifeTextFinBudgetSpentPct(int pct, int day, int dayPct) {
    return '$pct% 使用 · 月の$day日目（$dayPct%）';
  }

  @override
  String lifeTextFinBudgetOverText(String cat, String amount) {
    return '$catは予算を $amount 超えています。';
  }

  @override
  String get lifeTextFinNoBudgets => 'まだ予算がありません。';

  @override
  String get lifeTextFinMethodFlat => '固定の上限';

  @override
  String get lifeTextFinMethod503020 => '50/30/20';

  @override
  String get lifeTextFinMethodLabel => '予算の方式';

  @override
  String get lifeTextFinNoIncomeNote => '今月は収入の記録がないため、目標を計算できません。';

  @override
  String get lifeTextFinAllAssigned => 'すべての収入を割り当て済みです。';

  @override
  String lifeTextFinUnassigned(String amount) {
    return '未割り当て：$amount';
  }

  @override
  String lifeTextFinOverAssigned(String amount) {
    return '$amount 割り当て超過';
  }

  @override
  String lifeTextFinOverPctLine(int pct, String amount) {
    return '↑ $pct% · $amount 超過';
  }

  @override
  String lifeTextFinPctLine(int pct) {
    return '$pct%';
  }

  @override
  String lifeTextFinWeekShort(int n) {
    return '第$n週';
  }

  @override
  String get lifeTextFinTopMerchants => '多い順';

  @override
  String lifeTextFinPurchases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 件の購入',
      one: '1 件の購入',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinWeeklyChart(String cat) {
    return '$catの週ごとの支出グラフ';
  }

  @override
  String get lifeTextFinNoCategoryTx => '今月、このカテゴリの取引はありません。';

  @override
  String get lifeTextFinTotalGoalProgress => '目標の合計進捗';

  @override
  String lifeTextFinGoalsAvg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n件の目標の平均',
      one: '1件の目標の平均',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinEtaDone => '目標を達成しました。';

  @override
  String lifeTextFinEtaAt(String when) {
    return 'このペースなら $when ごろ完了します';
  }

  @override
  String get lifeTextFinEtaNone => '毎月の積立がないため、見積もりはありません。';

  @override
  String get lifeTextFinEstimatedEnd => '完了予定';

  @override
  String get lifeTextFinTargetDate => '目標日';

  @override
  String get lifeTextFinNeededPerMonth => '期日に間に合わせるための月額';

  @override
  String lifeTextFinAssetsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n件の資産',
      one: '1件の資産',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinAllocation => '配分';

  @override
  String get lifeTextFinHoldings => '保有銘柄';

  @override
  String get lifeTextFinNoAssets => 'まだ資産がありません。';

  @override
  String get lifeTextFinShare => 'ポートフォリオに占める割合';

  @override
  String get lifeTextFinQuantity => '数量';

  @override
  String get lifeTextFinAvgCost => '平均取得単価';

  @override
  String get lifeTextFinTotalCost => '取得総額';

  @override
  String get lifeTextFinVsCost => '取得額との比較';

  @override
  String get lifeTextFinPricesDelayed => '価格は遅れて表示されることがあります。';

  @override
  String get lifeTextFinValuesUserEntered => '値はあなたが入力した内容に基づいています。';

  @override
  String get lifeTextFinMonthlyTotal => '月額合計（概算）';

  @override
  String lifeTextFinSubsSummary(int n, String yearly) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n件のサブスクリプション · 年間 ≈ $yearly',
      one: '1件のサブスクリプション · 年間 ≈ $yearly',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinNoSubs => 'まだサブスクリプションがありません。';

  @override
  String get lifeTextFinDueBadge => '期日到来';

  @override
  String lifeTextFinNextCharge(String date) {
    return '次回：$date';
  }

  @override
  String get lifeTextFinPerMonth => '/月';

  @override
  String get lifeTextFinPerYear => '/年';

  @override
  String get lifeTextFinanceRecordTitle => '家計の記録';

  @override
  String get lifeTextFinanceRecordTag => '追加のしかた';

  @override
  String get lifeTextFinanceRecordHow =>
      'チャットに支出や収入を書いてください。例：「食料品に640使った」。チャットの + ボタンでレシートの写真も追加できます。';

  @override
  String get lifeTextFinanceRecordPendingTitle => '未完了の記録';

  @override
  String get lifeTextFinanceRecordPendingNote =>
      '前の記録が未完了の可能性があります。続けて完了させてください。';

  @override
  String get lifeTextFinanceRecordResume => '記録を完了する';

  @override
  String get lifeTextFinanceRulesScreenTitle => 'カテゴリルール';

  @override
  String get lifeTextFinanceRulesIntro =>
      '取引がルールに一致すると、自動的にそのカテゴリに入ります。ルールは順番に確認され、最初に一致したものが適用されます。';

  @override
  String lifeTextFinanceRulesActiveCount(int active, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total件中$active件のルールがオン',
      one: '1件中$active件のルールがオン',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinanceRulesEmpty => 'まだルールがありません。';

  @override
  String get lifeTextFinanceRulesOpContains => 'を含む';

  @override
  String get lifeTextFinanceRulesOpEquals => 'と一致';

  @override
  String get lifeTextFinanceRulesOpStartsWith => 'で始まる';

  @override
  String get lifeTextFinanceRulesClearsCategory => 'カテゴリを外す';

  @override
  String lifeTextFinanceRulesPriority(int p) {
    return '優先度 $p';
  }

  @override
  String get lifeTextCashflowScreenTitle => 'キャッシュフロー';

  @override
  String get lifeTextCashflowBeta => 'テスト版';

  @override
  String get lifeTextCashflowWeeklyOutTitle => '週ごとの支出';

  @override
  String lifeTextCashflowWeekLabel(int n) {
    return '第$n週';
  }

  @override
  String lifeTextCashflowChartSemantics(String summary) {
    return '週ごとの支出見込みの棒グラフ。$summary';
  }

  @override
  String lifeTextCashflowInsightPeak(int week, String amount) {
    return '支出見込みが最も多いのは第$week週で、$amountです。';
  }

  @override
  String get lifeTextAssetsHeroLabel => 'あなたの資産';

  @override
  String lifeTextAssetsUpcomingJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今後のタスク $n件',
      one: '今後のタスク 1件',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsNoUpcoming => '今後のタスクはありません';

  @override
  String get lifeTextAssetsEmptyNeutral => 'まだ資産がありません。';

  @override
  String lifeTextAssetsDueCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n件のタスク',
      one: '1件のタスク',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextAssetsKvPurchaseDate => '購入日';

  @override
  String get lifeTextAssetsKvPurchaseCost => '購入費用';

  @override
  String get lifeTextAssetsKvWarranty => '保証期限';

  @override
  String get lifeTextAssetsKvSerial => 'シリアル番号';

  @override
  String get lifeTextAssetsKvMileage => '走行距離';

  @override
  String get lifeTextAssetsInFinance => '家計に計上済み';

  @override
  String get lifeTextAssetsNotFound => '資産が見つかりません。';

  @override
  String get lifeTextAssetsGateTitle => '資産の追加と編集';

  @override
  String get lifeTextAssetsGateBody =>
      'この画面では資産の追加や編集はできません。ここでは確認のみで、質問はチャットでできます。';

  @override
  String get lifeTextLifeCenterHeroLabel => '今日の価値観との一致';

  @override
  String get lifeTextLifeCenterEntriesTitle => '今日の記録';

  @override
  String get lifeTextLifeCenterEntriesEmpty => '今日の記録はありません。';

  @override
  String lifeTextLifeCenterEntryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n件の記録',
      one: '1件の記録',
    );
    return '$_temp0';
  }

  @override
  String lifeTextSearchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n件の結果',
      one: '1件の結果',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatIntro => '記録の整理のしかたです。';

  @override
  String get lifeTextCatEmpty => 'まだカテゴリがありません。';

  @override
  String get lifeTextCatNoMatch => '一致するカテゴリがありません。';

  @override
  String get lifeTextCatLoadFailed => 'カテゴリを読み込めませんでした。';

  @override
  String lifeTextCatArchivedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n件のカテゴリ',
      one: '1件のカテゴリ',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextCatNotFound => 'カテゴリが見つかりません。';

  @override
  String get lifeTextCatDelete => 'カテゴリを削除';

  @override
  String lifeTextCatRangeDays(int d) {
    return '$d日';
  }

  @override
  String get lifeTextArchivedIntro => 'アーカイブしたカテゴリは非表示になりますが、過去の記録は残ります。';

  @override
  String get lifeTextArchivedEmpty => 'アーカイブしたカテゴリはありません。';

  @override
  String get lifeTextTrkIntro => '記録している項目と目標です。';

  @override
  String lifeTextTrkPinned(int n, int max) {
    return 'ピン留め · $n / $max';
  }

  @override
  String get lifeTextTrkMenu => 'オプション';

  @override
  String get lifeTextTrkDeletedTitle => '削除した記録';

  @override
  String get lifeTextTrkDeletedEmpty => '削除した記録はありません。';

  @override
  String get lifeTextTrkTarget => '目標';

  @override
  String get lifeTextTrkLoadFailed => '記録を読み込めませんでした。';

  @override
  String get lifeTextEduWeekLabel => '今週 · 勉強';

  @override
  String get lifeTextEduWeekChartLabel => '直近7日間 · 1日あたりの学習時間（分）';

  @override
  String get lifeTextEduWeekHint => '学習を記録すると、週の合計と日ごとの内訳がここに表示されます。';

  @override
  String get lifeTextEduTodayTitle => '今日の学習';

  @override
  String get lifeTextEduTodayEmpty => '今日はまだ学習の記録がありません。';

  @override
  String lifeTextEduTodayTotal(String duration) {
    return '今日の合計 $duration';
  }

  @override
  String get lifeTextEduMoreTitle => '学習ツール';

  @override
  String get lifeTextEduNavPlan => '週間プラン';

  @override
  String get lifeTextEduNavAnalytics => '分析';

  @override
  String get lifeTextEduLoadError => 'データを読み込めませんでした。';

  @override
  String get lifeTextEduCoursesEmpty => 'まだ講座がありません。';

  @override
  String get lifeTextEduBooksEmpty => 'まだ本がありません。';

  @override
  String lifeTextEduCoursesSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '進行中 · $n講座',
      one: '進行中 · 1講座',
    );
    return '$_temp0';
  }

  @override
  String lifeTextEduBooksSummary(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '読書中 · $n冊',
      one: '読書中 · 1冊',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduTypeOnline => 'オンライン講座';

  @override
  String get lifeTextEduTypeSelfStudy => '独学';

  @override
  String get lifeTextEduFocusNoCourses =>
      '集中時間を記録する科目がまだありません。チャットで科目名つきの学習記録を追加すると、ここで選べます。';

  @override
  String lifeTextEduFocusSessionDots(int done, int total) {
    return '$totalセット中$doneセット完了';
  }

  @override
  String lifeTextEduDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n日',
      one: '1日',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanTitle => '週間プラン';

  @override
  String lifeTextEduPlanCourseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n講座で学習を計画',
      one: '1講座で学習を計画',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextEduPlanEmpty => '保存された週間プランはありません。';

  @override
  String lifeTextEduReviewVsPlan(String done, String planned) {
    return '計画 $planned のうち $done を学習';
  }

  @override
  String lifeTextEduReviewNoPlan(String done) {
    return '$done を学習 · 今週のプランなし';
  }

  @override
  String get lifeTextEduReviewStudied => '学習済み';

  @override
  String get lifeTextEduReviewSubjects => '科目別';

  @override
  String get lifeTextEduReviewEmpty => '今週はまだ学習の記録がありません。';

  @override
  String lifeTextEduSubjectOf(String done, String planned) {
    return '$done / $planned';
  }

  @override
  String get lifeTextEduSubjectReached => '↑ 目標達成';

  @override
  String get lifeTextEduSubjectLow => '↓ 目標の半分未満';

  @override
  String get lifeTextEduSubjectOnTrack => '→ 順調';

  @override
  String get lifeTextEduAnalyticsTitle => '学習分析';

  @override
  String get lifeTextEduPremiumTag => 'Premium';

  @override
  String get lifeTextEduAnalyticsHeroLabel => '直近30日間 · 学習';

  @override
  String get lifeTextEduAnalyticsByWeekday => '曜日ごとの平均（分）';

  @override
  String lifeTextEduAnalyticsChartSummary(String detail) {
    return '曜日ごとの平均学習時間（分）。$detail';
  }

  @override
  String lifeTextEduAnalyticsBestDay(String day, int minutes) {
    return '最も学習するのは$dayで、1日あたり約 $minutes 分です。';
  }

  @override
  String get lifeTextEduAnalyticsSubjects => '科目の内訳';

  @override
  String get lifeTextEduAnalyticsEmpty => '直近30日間の学習記録はありません。';

  @override
  String get lifeTextEduHistoryHeatmap => '継続マップ';

  @override
  String lifeTextEduHistoryHeatSummary(int days, String top) {
    return '直近90日のうち $days 日学習しました。最も多かったのは$topです。';
  }

  @override
  String get lifeTextEduHistoryRecentWeeks => '最近の週';

  @override
  String get lifeTextEduHistoryRecentDays => '最近の学習日';

  @override
  String get lifeTextEduHistoryYesterday => '昨日';

  @override
  String get lifeTextEduHistoryEmpty => 'まだ学習の記録がありません。';

  @override
  String get lifeTextEduRoutineTitle => '週間ルーティン';

  @override
  String get lifeTextEduRoutineNone => '保存された週間ルーティンはありません。';

  @override
  String get lifeTextEduRoutineDayEmpty => 'この日のブロックはありません。';

  @override
  String get lifeTextStudyChatAdd => 'チャットで学習記録を追加';

  @override
  String get lifeTextProgramDaysSection => '日程';

  @override
  String get lifeTextProgramLoadFailed => 'プログラムを読み込めませんでした。';

  @override
  String get lifeTextProgramNoneTitle => 'まだプログラムがありません';

  @override
  String get lifeTextProgramNoneNote => '利用できるプログラムはありません。';

  @override
  String get lifeTextProgramChatNote => 'プログラムについての質問はチャットでできます。';

  @override
  String lifeTextProgramDuration(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日間',
      one: '1日間',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayOf(int day, int total) {
    return '$day日目 / $total';
  }

  @override
  String lifeTextProgramDoneOf(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total日中$done日完了',
      one: '1日中$done日完了',
    );
    return '$_temp0';
  }

  @override
  String lifeTextProgramDayLabel(int day) {
    return '$day日目';
  }

  @override
  String lifeTextProgramWeekLetter(int week) {
    return '第$week週 · あなたへの手紙';
  }

  @override
  String get lifeTextProgramStart => 'プログラムを始める';

  @override
  String get lifeTextProgramStartedTag => '開始済み';

  @override
  String get lifeTextProgramAbandon => 'プログラムをやめる';

  @override
  String get lifeTextProgramTodayDone => '今日は完了です';

  @override
  String get lifeTextProgramFinishedTag => '完了';

  @override
  String get lifeTextProgramStatusPending => '未着手';

  @override
  String lifeTextProgramStartedSnack(String name) {
    return '「$name」を開始しました。';
  }

  @override
  String lifeTextProgramResumedSnack(String name) {
    return '「$name」を再開しました。';
  }

  @override
  String lifeTextProgramPausedSnack(String name) {
    return '「$name」を一時停止しました。いつでも再開できます。';
  }

  @override
  String lifeTextProgramRestartedSnack(String name) {
    return '「$name」をやり直しました。';
  }

  @override
  String lifeTextProgramStoppedSnack(String name) {
    return '「$name」を終了しました。';
  }

  @override
  String lifeTextProgramDayDoneSnack(int day) {
    return '$day日目が完了しました。';
  }

  @override
  String lifeTextProgramDayDoneRoutinesSnack(int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$day日目が完了 · ルーティンを$count件追加しました。',
      one: '$day日目が完了 · ルーティンを1件追加しました。',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextProgramAbandonTitle => 'プログラムをやめますか？';

  @override
  String lifeTextProgramAbandonBody(String name) {
    return '「$name」を終了します。進捗は保存され、もう一度始められます。';
  }

  @override
  String get lifeTextProgramAbandonConfirm => 'やめる';

  @override
  String lifeTextProgramPausedNote(String name) {
    return '「$name」は一時停止中です。再開すると、止めたところから続きます。';
  }

  @override
  String get lifeTextProgramRoutineAsk => 'プログラムが終了しました。質問はチャットでできます。';

  @override
  String lifeTextProgramSkippedDays(int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '$missed日スキップ',
      one: '1日スキップ',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n件の目標',
      one: '1件の目標',
    );
    return '$_temp0';
  }

  @override
  String lifeTextFinGoalsMonthly(String monthly) {
    return '月 $monthly';
  }

  @override
  String get lifeTextAssetsNearestToday => '最も近いのは今日です';

  @override
  String lifeTextAssetsNearestInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '最も近いのは$days日後です',
      one: '最も近いのは1日後です',
    );
    return '$_temp0';
  }

  @override
  String get lifeTextFinSeeAll => 'すべて表示';

  @override
  String get lifeTextFinTypeTransfer => '振替';

  @override
  String get lifeTextFinMethodZero => 'ゼロベース';

  @override
  String get lifeTextFinanceRecordRetry => 'もう一度試す';

  @override
  String get lifeTextFinanceRulesOn => 'オン';

  @override
  String get lifeTextAssetsDetailInfo => '詳細';

  @override
  String get lifeTextCatStateArchived => 'アーカイブ済み';

  @override
  String get lifeTextCatEntryCount => '記録数';

  @override
  String get lifeTextTrkArchived => 'アーカイブ済み';

  @override
  String get lifeTextTrkEmptyArchived => 'アーカイブした測定はありません。';

  @override
  String get lifeTextTrkNoTarget => '目標なし';

  @override
  String get lifeTextEduRetry => 'もう一度試す';

  @override
  String get lifeTextEduOngoing => '進行中';

  @override
  String get lifeTextEduFinished => '完了';

  @override
  String get lifeTextEduPlanCoursesLabel => '講座';

  @override
  String get lifeTextEduReviewPlanned => '計画';

  @override
  String get lifeTextEduAnalyticsStreak => '連続日数';

  @override
  String get lifeTextProgramActiveSection => '進行中';

  @override
  String get crisisBodyOfficial =>
      '書いてくれてありがとう。LifeOSは緊急時に助けることはできません。このテキストはAIに送信されていません。今すぐ危険な状態なら、地域の緊急番号に電話してください。';

  @override
  String get crisisNoCheckedLine =>
      'ここには、あなたの国について確認済みの相談窓口がありません。地域の緊急番号はいつでも助けになります。';

  @override
  String crisisCallLine(String name, String number) {
    return '$nameに電話：$number';
  }

  @override
  String crisisLineSource(String host, String date) {
    return '出典：$host（$dateに確認）';
  }

  @override
  String crisisEmergencyNumber(String number) {
    return '緊急番号：$number';
  }

  @override
  String searchHealthAverage(String value, int count) {
    return '平均：$value · 記録：$count';
  }

  @override
  String searchHealthRange(String low, String high) {
    return '最低：$low · 最高：$high';
  }

  @override
  String searchHealthTotal(String value) {
    return '合計：$value';
  }

  @override
  String get searchHealthNote => 'あなた自身の記録を足し合わせただけです。医学的な評価ではありません。';

  @override
  String crisisLinesCountry(String country) {
    return 'これらの番号は、この端末があると思われる国（$country）のものです（モバイルネットワークまたはタイムゾーンによる）。別の場所にいる場合は、その地域の緊急番号に電話してください。';
  }

  @override
  String get imageTextEntry => '写真から文字を読み取る';

  @override
  String get imageTextTitle => '写真の文字';

  @override
  String get imageTextIntro =>
      '写真はこの端末上で読み取られます。どこにも送信されず、この画面を離れると削除されます。自分でテキストを送るまで、何も保存されません。';

  @override
  String get imageTextUnavailable => 'この端末はまだ写真から文字を読み取れません。代わりにテキストを入力できます。';

  @override
  String get imageTextLatinOnly =>
      'この端末で読み取れるのはラテン文字（A、B、C）だけです。ほかの文字は誤った文字になることがあります。';

  @override
  String get imageTextOtherLetters =>
      'この端末で写真から読み取れるのはラテン文字（A、B、C）だけで、日本語の文字は読み取れません。代わりにテキストを入力できます。';

  @override
  String get imageTextFromGallery => '写真を選ぶ';

  @override
  String get imageTextFromCamera => '写真を撮る';

  @override
  String get imageTextCropHint => '一部だけ読み取るには、写真の上をドラッグしてください。';

  @override
  String get imageTextReadPart => 'この部分を読み取る';

  @override
  String get imageTextWholePhoto => '写真全体';

  @override
  String get imageTextNothingFound => 'ここでは文字が見つかりませんでした。別の部分か別の写真を試してください。';

  @override
  String get imageTextFailed => 'この写真を読み取れませんでした。別の写真を試してください。';

  @override
  String get imageTextCheckFigures =>
      '印の付いた行を確認してください。読み取りの誤りは数字に多く出ます。どの行も修正できます。';

  @override
  String get imageTextUse => 'このテキストを使う';

  @override
  String get srcImportTitle => 'ほかのアプリから取り込む';

  @override
  String get srcImportAsk => 'このファイルはどのアプリのものですか？';

  @override
  String get srcImportAskOther => 'どれでもない';

  @override
  String get srcImportHabits => 'それぞれの習慣はどのルーティンですか？ルーティンを選ばなかった習慣は取り込みません。';

  @override
  String get srcImportMoods => 'それぞれのラベルはどの気分ですか？気分を選ばなかったラベルは取り込みません。';

  @override
  String get srcImportSkip => '取り込まない';

  @override
  String get srcImportShowPreview => 'プレビューを表示';

  @override
  String get srcImportPreviewNote => 'あなたが「はい」と言うまで何も保存しません。';

  @override
  String srcImportToAdd(int count) {
    return '追加：$count';
  }

  @override
  String srcImportKnown(int count) {
    return 'すでにある：$count';
  }

  @override
  String srcImportMaybe(int count) {
    return 'すでにあるかもしれないのでそのまま：$count';
  }

  @override
  String srcImportAttachments(int count) {
    return '添付は数えただけで取り込みません：$count';
  }

  @override
  String srcImportRefused(int count) {
    return '取り込まない行：$count';
  }

  @override
  String srcImportSave(int count) {
    return 'はい、保存する（$count）';
  }

  @override
  String get srcImportNothingNew => '新しく追加するものはありません。';

  @override
  String srcImportSaved(int count) {
    return '保存しました：$count';
  }

  @override
  String get srcImportUndo => 'この取り込みをすべて元に戻す';

  @override
  String srcImportUndone(int count) {
    return '元に戻しました：$count';
  }

  @override
  String srcImportKeptChanged(int count) {
    return '取り込み後に変更されたので残しました：$count';
  }

  @override
  String get srcImportOtherOwner => 'アカウントが変わりました。何も保存していません。';

  @override
  String get srcImportFileError => 'このファイルを読めませんでした。何も保存していません。';

  @override
  String get srcImportTooLarge => 'このファイルは大きすぎて取り込めません。何も保存していません。';

  @override
  String get srcImportReasonDate => '日付が読めない';

  @override
  String get srcImportReasonMood => '不明な気分';

  @override
  String get srcImportReasonValue => '不明な値';

  @override
  String get srcImportReasonPeriod => '取り込める範囲外の日付';

  @override
  String get srcImportReasonNoTarget => '保存先がない（ルーティン未選択、または文章なし）';

  @override
  String get srcImportReasonEarlierMood => '同じ日の前の気分';

  @override
  String get srcImportReasonNotMarked => 'あなたではなくアプリが記入';

  @override
  String get srcImportReasonMissed => '未達成として記録';

  @override
  String get srcImportReasonOther => '読める形式ではない';

  @override
  String get srcImportReasonSameDay => '同じ日のもう一つの記録';

  @override
  String srcImportNotSaved(int count) {
    return '保存されなかった件数：$count';
  }

  @override
  String get srcImportSaveStopped =>
      'エラーで保存が止まりました。保存済みのものは残ります。ファイルをもう一度開くと確認できます。';

  @override
  String get srcImportUndoStopped => 'エラーで取り消しが止まりました。もう一度お試しください。';

  @override
  String get srcImportUndoOtherOwner => 'アカウントが変わりました。何も取り消されていません。';

  @override
  String get srcImportNothingUndone => '取り消すものはありませんでした。';

  @override
  String srcImportUndoOpen(int count) {
    return 'まだ取り消されていない件数：$count。もう一度取り消してください。';
  }

  @override
  String get srcStatementName => '銀行またはカードの明細';

  @override
  String get srcStatementAccount => '口座名';

  @override
  String get srcStatementAccountHint =>
      'この口座には毎回同じ名前を使ってください。どのファイルでも同じ取引だとわかります。';

  @override
  String get srcStatementSignMinus => '出金にマイナスが付いている';

  @override
  String get srcStatementSignPlus => '出金にプラスが付いている、または記号がない';

  @override
  String get srcStatementSignAllIn => '出金はなく、すべて入金';

  @override
  String get srcStatementDayFirst => '日が先';

  @override
  String get srcStatementMonthFirst => '月が先';

  @override
  String get srcStatementDecimal => 'このファイルの小数の書き方はどちらですか？';

  @override
  String srcStatementTotals(String income, String expense) {
    return '入金：$income · 出金：$expense';
  }

  @override
  String get srcStatementCheck => '保存する前に金額と符号を確認してください。';

  @override
  String get srcStatementMaybe =>
      'すでに記録にあるかもしれません。保存済みのものはそのまま残ります。別の取引の場合だけ「両方残す」を選んでください。';

  @override
  String get srcImportReasonCurrency => 'お金のプロフィールと違う通貨';

  @override
  String get srcImportReasonTransfer => '自分の口座間の移動';

  @override
  String get srcMonarchNote => '自分の口座間の移動は、Monarch の英語のカテゴリ名が付いている場合に除外されます。';

  @override
  String get affordTitle => 'これを買う余裕はある？';

  @override
  String get affordIntro =>
      '先月までの3か月分のあなた自身のお金の記録を、入力した価格と並べて表示します。金融アドバイスではありません。決めるのはあなたです。';

  @override
  String get affordPriceLabel => '価格';

  @override
  String affordPriceLine(String price) {
    return '入力した価格：$price';
  }

  @override
  String get affordPriceInvalid => '120 や 120.50 のように金額を入力してください。';

  @override
  String get affordMoneyIn => '入金';

  @override
  String get affordMoneyOut => '出金';

  @override
  String get affordNoRecords => '記録なし';

  @override
  String get affordNothing => '先月までの3か月分で表示できるお金の記録がないか、お金の分野がオフになっています。';

  @override
  String get weeklySupportTitle => '週ごとに見ているもの';

  @override
  String get weeklySupportIntro =>
      '選んだ項目ごとに、先週までの2週間分のあなた自身の記録を並べて表示します。目標もアドバイスもありません。どうするかはあなたが決めます。';

  @override
  String get weeklySupportNoneChosen => '毎週見たい項目を選んでください。';

  @override
  String get weeklySupportNothing => 'この週に表示できる記録はありません。';

  @override
  String get weeklySupportChoose => '見る項目を選ぶ';

  @override
  String get experimentTitle => 'あなた自身の実験';

  @override
  String get experimentIntro =>
      '記録しているものと測っているものを選びます。前者がある日とない日を、あなた自身の記録だけで、この端末の中で並べます。';

  @override
  String get experimentStart => '実験を始める';

  @override
  String get experimentConditionLabel => '記録がある日';

  @override
  String get experimentOutcomeLabel => '見る項目';

  @override
  String get experimentConsent =>
      '今日からアプリはこの端末上のあなたの健康の記録を読み、この2つを並べて表示します。端末の外には何も出ません。原因を示すものではなく、医学的な助言でもありません。いつでもやめられ、その場合は実験の内容は何も残りません。';

  @override
  String get experimentAgree => '同意します';

  @override
  String experimentDaysWith(String thing) {
    return '$thingがある日';
  }

  @override
  String experimentDaysWithout(String thing) {
    return '$thingがない日';
  }

  @override
  String get experimentNoCause => 'これは原因を示すものではありません。あなたの記録を並べただけです。';

  @override
  String get experimentStop => '実験をやめる';

  @override
  String get experimentTooEarly => '開始からまだまる1日たっていません。';

  @override
  String get experimentNothing => 'これらの日に表示できる記録はありません。';

  @override
  String get decisionNotWhole => 'ここには表示しません。これらの記録はオフになっているか、すべてを読み取れません。';

  @override
  String get stripKindAsset => '持ち物';

  @override
  String get stripKindTracker => '新しい測定';

  @override
  String get stripKindCategory => '新しいカテゴリ';

  @override
  String get stripKindPlan => 'プラン';

  @override
  String get stripKindFinanceRule => 'カテゴリのルール';

  @override
  String get stripKindBudget => '予算';

  @override
  String get stripKindFinanceGoal => '貯蓄目標';

  @override
  String get stripKindSubscription => 'サブスクリプション';

  @override
  String get stripKindPortfolio => '保有資産';

  @override
  String get stripKindStudy => '学習';

  @override
  String get stripKindWorkout => '運動';

  @override
  String get stripKindMeal => '食事';

  @override
  String get stripKindBody => '体の測定';

  @override
  String get stripKindVitals => '脈拍と血圧';

  @override
  String get stripKindTask => 'タスク';

  @override
  String get stripKindRoutine => 'ルーティン';

  @override
  String get stripKindLifePlan => '人生の計画';

  @override
  String get stripKindLifePlanProgress => '計画の進み具合';

  @override
  String get stripKindHabitCheck => '習慣';

  @override
  String get stripKindJournal => '日記';

  @override
  String get stripKindOther => '記録';

  @override
  String get stripFieldEntity => '関連先';

  @override
  String get stripFieldName => '名前';

  @override
  String get stripFieldTitle => 'タイトル';

  @override
  String get stripFieldCategory => 'カテゴリ';

  @override
  String get stripFieldPeriod => '期間';

  @override
  String get stripFieldNextCharge => '次回の請求';

  @override
  String get stripFieldPattern => 'メモの言葉';

  @override
  String get stripFieldType => '種類';

  @override
  String get stripFieldQuantity => '数量';

  @override
  String get stripFieldAmountTold => '伝えた金額';

  @override
  String get stripFieldRole => '金額の意味';

  @override
  String get stripFieldThing => '持ち物';

  @override
  String get stripFieldThingKind => '持ち物の種類';

  @override
  String get stripFieldBoughtOn => '購入日';

  @override
  String get stripFieldWarranty => '保証期限';

  @override
  String get stripFieldReminder => 'リマインダー';

  @override
  String get stripFieldDue => '期日';

  @override
  String get stripFieldKm => '走行距離';

  @override
  String get stripFieldCadence => '頻度';

  @override
  String get stripFieldTarget => '目標';

  @override
  String get stripFieldUnit => '単位';

  @override
  String get stripFieldMinutes => '分数';

  @override
  String get stripFieldFoods => '食べたもの';

  @override
  String get stripFieldCalories => 'カロリー';

  @override
  String get stripFieldGrams => 'グラム';

  @override
  String get stripFieldMeal => '食事';

  @override
  String get stripFieldMetric => '測定項目';

  @override
  String get stripFieldLower => '下の値';

  @override
  String get stripFieldUpper => '上の値';

  @override
  String get stripFieldActivity => '内容';

  @override
  String get stripFieldState => '状態';

  @override
  String get stripFieldCloses => '完了するタスク';

  @override
  String get stripFieldRoutine => 'ルーティン';

  @override
  String get stripFieldDays => '曜日';

  @override
  String get stripFieldHorizon => '期間';

  @override
  String get stripFieldPlan => '計画';

  @override
  String get stripFieldPercent => '進み具合';

  @override
  String get stripFieldText => '本文';

  @override
  String get stripFieldPreview => 'プレビュー';

  @override
  String get stripFieldCourse => '講座または本';

  @override
  String get stripFieldOther => '項目';

  @override
  String get stripEntityNone => 'どれでもない';

  @override
  String get stripEntityChoose => 'この名前の記録が複数あります。1つ選ぶか、どれでもないを選んでください。';

  @override
  String get stripValueUnreadable => '不明';

  @override
  String get stripPeriodQuarterly => '3か月ごと';

  @override
  String get stripPortfolioTypeStock => '株式';

  @override
  String get stripPortfolioTypeCrypto => '暗号資産';

  @override
  String get stripPortfolioTypeGold => '金';

  @override
  String get stripPortfolioRoleUnit => '1つあたりの価格';

  @override
  String get stripPortfolioRoleTotal => '支払った合計';

  @override
  String get stripPortfolioRoleValue => '伝えた現在の価値';

  @override
  String stripProblemAsked(String field) {
    return '$fieldがまだありません。タップして入力してください。';
  }

  @override
  String stripProblemNotADay(String field) {
    return '$fieldが日付ではありません。日付を選んでください。';
  }

  @override
  String stripProblemFuture(String field) {
    return '$fieldが今日より後です。今日かそれ以前の日を選んでください。';
  }

  @override
  String stripProblemPast(String field) {
    return '$fieldは今日より後にしてください。';
  }

  @override
  String stripProblemTooLong(String field) {
    return '$fieldが長すぎます。短くしてください。';
  }

  @override
  String stripProblemNotPositive(String field) {
    return '$fieldは0より大きくしてください。';
  }

  @override
  String stripProblemRange(String field) {
    return '$fieldが保存できる範囲の外です。確認してください。';
  }

  @override
  String get stripProblemMoodRange => '気分は1〜5の整数です。';

  @override
  String stripProblemUnit(String field) {
    return '$fieldの単位が合いません。確認してください。';
  }

  @override
  String stripProblemChoose(String field) {
    return '$fieldを選んでください。';
  }

  @override
  String stripProblemNoSource(String field) {
    return '$fieldがあなたの言葉に見つかりません。確認してください。';
  }

  @override
  String get stripProblemPressureOrder => '下の値は上の値より小さくしてください。';

  @override
  String get stripAlreadySavedThatDay => 'その日に同じような記録がすでにあります。';

  @override
  String get storyFinanceRuleExists => 'このルールはすでにあります。新しく追加されるものはありません。';

  @override
  String storyAssetThingExists(String name) {
    return '$nameはすでに持ち物にあります。そのまま残ります。2つ目は作られません。';
  }

  @override
  String stripHorizonYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count年',
      one: '1年',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMinutes(String value) {
    return '$value分';
  }

  @override
  String stripUnitHours(String value) {
    return '$value時間';
  }

  @override
  String stripUnitSteps(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString歩',
      one: '1歩',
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
      other: '$countString杯',
      one: '1杯',
    );
    return '$_temp0';
  }

  @override
  String stripUnitMood(String value) {
    return '5段階中$value';
  }

  @override
  String stripUnitBpm(String value) {
    return '$value 拍/分';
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
      other: '$countString単位',
      one: '1単位',
    );
    return '$_temp0';
  }

  @override
  String get stripEntityKindPerson => '人';

  @override
  String get stripEntityKindAccount => '口座';

  @override
  String get stripEntityKindPlace => '場所';

  @override
  String get stripEntityKindThing => '持ち物';

  @override
  String storySubscriptionCurrencyKept(String currency) {
    return 'このサブスクリプションは$currencyで管理されています。別の通貨での変更は行われず、換算もされません。';
  }

  @override
  String storyPortfolioTypeKept(String name) {
    return '$nameは別の種類の資産として保存されています。種類は変更されず、何も保存されませんでした。';
  }

  @override
  String get stripCurrencyKept => 'これは別の通貨で管理されています。別の通貨での変更は行われず、換算もされません。';

  @override
  String get storyFinanceRuleNoMovements =>
      'ここでは取引を読み込めないため、このルールのプレビューはありません。何も保存されません。';

  @override
  String get stripSourceBank => '銀行明細';

  @override
  String get stripSourceFile => 'インポートしたファイル';

  @override
  String get searchWordOther => 'その他';

  @override
  String get searchWordAssetStock => '株式';

  @override
  String get searchWordAssetCrypto => '暗号資産';

  @override
  String get searchWordAssetGold => '金';

  @override
  String get searchWordAssetCash => '現金';

  @override
  String get searchWordBiweekly => '2週間ごと';

  @override
  String get searchWordQuarterly => '3か月ごと';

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
  String get searchWordPaused => '一時停止中';

  @override
  String get searchWordStopped => '中止';

  @override
  String get searchWordCompleted => '完了';

  @override
  String get searchWordStudy => '学習';

  @override
  String get meaningConsentTitle => '外部サービスによる意味検索';

  @override
  String meaningConsentBody(String recipient, String country) {
    return '記録を言葉だけでなく意味でも見つけられるように、LifeOS は $recipient（処理する国：$country）に次のものを送ります：検索が読める記録と保存されたメモリーのテキスト（オンにした分野のみ）、あなたが検索する言葉、アカウントを示すコード（名前やメールアドレスではありません）。サービスはテキストを数値に変えて返します。ここで同意するまで何も送られません。';
  }

  @override
  String get meaningConsentHealth =>
      'これらのテキストには健康に関する情報が含まれることがあります。同意すると、この送信に明示的に同意したことになります。この同意は他のすべての許可とは別で、同意しなくても他には何も変わりません。';

  @override
  String meaningConsentRetention(String recipient) {
    return '$recipient はテキストをこの数値を作るためだけに使い、ほかの目的には使いません。応答に必要な期間を超えて保持せず、同意を取り消してから 30 日以内にあなたのアカウントについて保持しているものをすべて削除します。この端末では、数値はアプリの実行中のみ保持されます。';
  }

  @override
  String meaningConsentWithdrawNote(String recipient) {
    return '同意はいつでも取り消せます。取り消すと検索は言葉だけで行われ、この端末の数値は削除され、$recipient にはあなたのアカウントについて保持しているものの削除を依頼します。';
  }

  @override
  String get meaningConsentOn => '許可済み';

  @override
  String get meaningConsentOff => '未許可';

  @override
  String get meaningConsentGrant => '同意する';

  @override
  String get meaningConsentWithdraw => '同意を取り消す';

  @override
  String get meaningConsentFailed => '保存できませんでした。選択は前のままです。';

  @override
  String meaningConsentForgetPending(String recipient) {
    return '同意を取り消しました。$recipient はまだ削除を確認していません。このページを開くたびに LifeOS が再度依頼します。';
  }

  @override
  String correctionLearnAsk(String words, String value) {
    return '「$words」という言葉を含むほかの記録にも $value を入れますか？';
  }

  @override
  String get correctionLearnOnce => '今回だけ';

  @override
  String get correctionLearnAlways => 'いつも';

  @override
  String get correctionLearnPreviewTitle => '何かが変わる前に';

  @override
  String get correctionLearnPreviewSub =>
      'これらの保存済みの記録には同じ言葉があります。そのままにする記録はチェックを外してください。変更はそれぞれ履歴から個別に取り消せます。';

  @override
  String get correctionLearnPreviewNone =>
      'ほかに変わる保存済みの記録はありません。このルールはこれから話す内容に使われます。';

  @override
  String correctionLearnNowNew(String from, String to) {
    return '現在：$from · 新しい値：$to';
  }

  @override
  String correctionLearnConflict(String value) {
    return '同じ言葉のルールがすでに $value を入れています。先にそのルールを取り下げてください。';
  }

  @override
  String get correctionLearnTakeBackOld => 'そのルールを取り下げる';

  @override
  String get correctionLearnApply => 'ルールを保存';

  @override
  String correctionLearnKept(int changed, int left) {
    return 'ルールを保存しました。変更：$changed · そのまま：$left';
  }

  @override
  String get correctionLearnNotKept => 'ルールは保存されませんでした。何も変更されていません。';

  @override
  String get correctionRulesTitle => '修正から学んだこと';

  @override
  String get correctionRulesEmpty => 'まだルールはありません。修正のあとに「いつも」を選べます。';

  @override
  String correctionRulesRule(String words, String value) {
    return '「$words」：$value';
  }

  @override
  String get correctionRulesWithdrawn => '取り下げ済み';

  @override
  String get correctionRulesWithdraw => '取り下げる';

  @override
  String get correctionRulesWithdrawAsk => 'このルールを取り下げますか？今後は何も変更しません。';

  @override
  String get correctionRulesWithdrawUndo => '取り下げて変更も元に戻す';

  @override
  String get correctionRulesWithdrawKeep => '取り下げて変更は残す';

  @override
  String get correctionRulesErase => '削除';

  @override
  String get correctionRulesEraseAsk => 'このルールを端末から削除しますか？変更した内容はそのまま残ります。';

  @override
  String correctionRulesLeft(int count) {
    return 'その後また変更されたためそのままにした記録：$count';
  }

  @override
  String get correctionLearnWords => 'このルールは、これらの言葉をすべて含む記録に使われます（外す言葉はタップ）：';

  @override
  String get countryNameAT => 'オーストリア';

  @override
  String get countryNameBE => 'ベルギー';

  @override
  String get countryNameBG => 'ブルガリア';

  @override
  String get countryNameHR => 'クロアチア';

  @override
  String get countryNameCY => 'キプロス';

  @override
  String get countryNameCZ => 'チェコ';

  @override
  String get countryNameDK => 'デンマーク';

  @override
  String get countryNameEE => 'エストニア';

  @override
  String get countryNameFI => 'フィンランド';

  @override
  String get countryNameFR => 'フランス';

  @override
  String get countryNameDE => 'ドイツ';

  @override
  String get countryNameGR => 'ギリシャ';

  @override
  String get countryNameHU => 'ハンガリー';

  @override
  String get countryNameIE => 'アイルランド';

  @override
  String get countryNameIT => 'イタリア';

  @override
  String get countryNameLV => 'ラトビア';

  @override
  String get countryNameLT => 'リトアニア';

  @override
  String get countryNameLU => 'ルクセンブルク';

  @override
  String get countryNameMT => 'マルタ';

  @override
  String get countryNameNL => 'オランダ';

  @override
  String get countryNamePL => 'ポーランド';

  @override
  String get countryNamePT => 'ポルトガル';

  @override
  String get countryNameRO => 'ルーマニア';

  @override
  String get countryNameSK => 'スロバキア';

  @override
  String get countryNameSI => 'スロベニア';

  @override
  String get countryNameES => 'スペイン';

  @override
  String get countryNameSE => 'スウェーデン';

  @override
  String get countryNameUS => 'アメリカ合衆国';

  @override
  String get countryNameGB => 'イギリス';

  @override
  String get countryNameBR => 'ブラジル';

  @override
  String get countryNameJP => '日本';

  @override
  String get countryNameKR => '韓国';

  @override
  String get countryNameTR => 'トルコ';

  @override
  String get healthReadTypes => '読み込む内容';

  @override
  String get healthTypeSleep => '睡眠';

  @override
  String get healthTypeWorkout => 'ワークアウト';

  @override
  String get healthTypeSteps => '歩数';

  @override
  String healthReadPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '過去$count日間',
      one: '過去$count日間',
    );
    return '$_temp0';
  }

  @override
  String healthReadSummary(String what, String period) {
    return '読み込む内容：$what、$period。';
  }

  @override
  String get healthReadNothing => '種類を1つ以上選んでください。';

  @override
  String get healthPausedNote => '一時停止中：「今すぐ読み込む」を選ぶまで何も読み込みません。';

  @override
  String get healthReadCancelled => '読み込みを取り消しました。何も保持していません。';

  @override
  String get healthForgetTitle => 'このソースを忘れますか？';

  @override
  String get healthForgetStays => '残るもの：すでに保存した記録。';

  @override
  String get healthForgetGoes => '消えるもの：接続、その印、種類と期間の選択、この画面で読み込んだが保存していないもの。';

  @override
  String get healthForgetSystem => 'システムで許可したアクセスは、システム設定でのみ取り消せます。';

  @override
  String chatEntryFrom(String area) {
    return '$areaから';
  }

  @override
  String get chatEntryHide => '隠す';

  @override
  String get chatEntryExampleHealth => '例：7時間寝た、水を2リットル飲んだ';

  @override
  String get chatEntryExampleFinance => '例：昼食に40使った';

  @override
  String get chatEntryExampleEducation => '例：英語を30分勉強した';

  @override
  String get chatEntryExampleLife => '例：朝ランニングした、金曜に母に電話';

  @override
  String get chatEntryExampleVehicle => '例：今日45,000kmで車を点検';

  @override
  String get rk1WroteDown => '書き留めました';

  @override
  String get rk1Field => '復元コード';

  @override
  String get rk1Check => 'コードを確認';

  @override
  String get rk1ShowAgain => 'コードをもう一度表示';

  @override
  String get rk1Hidden => 'LifeOS がバックグラウンドにある間、コードは隠されます。';

  @override
  String get rk1NotWritten =>
      '新しいコードは保存されませんでした。もう一度お試しください。保存されるまでは、以前のコードがあればそのまま保管してください。';

  @override
  String get syncKeysRowTitle => '暗号化同期のキー';

  @override
  String get syncKeysRowSub => '復元コード、お使いのスマートフォン、データに戻る方法';

  @override
  String get syncKeysTitle => '暗号化同期';

  @override
  String get syncKeysSignedOut => 'このスマートフォンでは、このアカウントの暗号化同期はオンになっていません。';

  @override
  String get syncKeysStartRowSub => 'このスマートフォンではオフです。ここから開始できます';

  @override
  String get syncKeysStartsWithCode =>
      'このスマートフォンでは暗号化同期がオフになっています。復元コードを作成すると、ここで自動的に始まります。同期されるデータは、暗号化されてこのスマートフォンから送信されます。';

  @override
  String get syncKeysStartsWithPairing =>
      'このスマートフォンでは暗号化同期がオフになっています。このスマートフォンが承認されるか、復元コードでデータが開くと、ここで自動的に始まります。';

  @override
  String get syncKeysSignInAgain => '安全のため、アカウントにもう一度ログインしてから、再度お試しください。';

  @override
  String get syncKeysFailed => 'うまくいきませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get syncKeysTryAgain => '再試行';

  @override
  String get syncKeysCancel => 'キャンセル';

  @override
  String get syncKeysCodeNoMatch =>
      'このコードでは、このアカウントの同期データを開けません。確認して、もう一度お試しください。';

  @override
  String get syncKeysSignInNeeded =>
      '新しいスマートフォンでは、まずこのアカウントにログインし、そのあとでコードを入力します。コードだけでは足りません。';

  @override
  String get syncKeysSignInApple =>
      'このアカウントにはパスワードがありません。Apple でログインします。新しいスマートフォンでは、まず同じ Apple アカウントでログインし、そのあとでコードを入力します。';

  @override
  String get syncKeysSignInGoogle =>
      'このアカウントにはパスワードがありません。Google でログインします。新しいスマートフォンでは、まず同じ Google アカウントでログインし、そのあとでコードを入力します。';

  @override
  String syncKeysStartedOver(String date) {
    return '暗号化同期は $date にやり直されました。それより前に同期したデータは、その後に設定したスマートフォンでは開けません。';
  }

  @override
  String get syncKeysOwed => 'キーが変わりました。いつでもデータに戻れるように、今すぐ新しい復元コードを作成してください。';

  @override
  String get syncKeysNoCode =>
      '復元コードがまだありません。新しいスマートフォンでデータを開けるように、今すぐ作成してください。';

  @override
  String get syncKeysReady =>
      'このスマートフォンは暗号化して同期しています。データを開けるのは、お使いのスマートフォンか、復元コードとアカウントの組み合わせだけです。';

  @override
  String get syncKeysNewCode => '新しい復元コードを作成';

  @override
  String get syncKeysAddPhone => 'スマートフォンを追加';

  @override
  String get syncKeysCodeSeen => 'コードを誰かに見られたかもしれない';

  @override
  String get syncKeysRemoveOthers => 'ほかのスマートフォンをすべて削除';

  @override
  String get syncKeysRemoveOthersBody =>
      'ほかのスマートフォンはすべて同期を停止し、今後追加するデータを読めなくなります。それらにすでにあるデータは残ります。もう一度ログインを求められることがあり、そのあとで新しい復元コードを作成します。';

  @override
  String get syncKeysRemoveOthersYes => '削除する';

  @override
  String get syncKeysOlderStays =>
      'この操作より前に同期したデータは、それを持っていたスマートフォンと、新しい復元コードで、引き続き開けます。';

  @override
  String get syncKeysPairThis => 'ほかのスマートフォンでこのスマートフォンを承認';

  @override
  String get syncKeysEnterCode => '復元コードを入力';

  @override
  String get syncKeysEnterCodeBody =>
      '書き留めた復元コードを入力してください。このスマートフォンに何かを保存する前に確認されます。';

  @override
  String get syncKeysOpen => 'データを開く';

  @override
  String get syncKeysOpened => '同期データがこのスマートフォンで再び開けるようになりました。';

  @override
  String get syncKeysOpenedOlder =>
      'コードで開けたのはデータの一部です。このコードを作成した後にキーが変わり、開けたのはその変更より前に同期したデータです。残りを開くには、ほかのスマートフォンでこのスマートフォンを承認してください。そのようなスマートフォンがない場合は、戻ってほかの方法をご覧ください。';

  @override
  String get syncKeysTakeBack => 'アカウントを取り戻す';

  @override
  String get syncKeysTakeBackBody =>
      'このスマートフォンには、やり直す前のキーがあります。取り戻すと、それらが再びアカウントのキーになります。ほかのスマートフォンはすべて、もう一度承認するまで同期を停止します。また、やり直した後に設定したスマートフォンがそれ以降に同期したデータは、ここでは開けません。もう一度ログインを求められることがあり、そのあとで新しい復元コードを作成します。';

  @override
  String get syncKeysTakeBackNo =>
      'このスマートフォンではアカウントを取り戻せません。以前に同期していたほかのスマートフォンか、復元コードを使ってください。';

  @override
  String get syncKeysStartOver => 'やり直す';

  @override
  String get syncKeysStartOverFirst =>
      '復元コードや、データのあるほかのスマートフォンはまだありますか？まずそちらをお試しください。やり直さずにデータを開けるかもしれません。';

  @override
  String get syncKeysStartOverBody =>
      'やり直すと、これまでに同期したデータはすべてロックされたままになります。このスマートフォンでは開けず、誰もあなたの代わりに開くことはできません。私たちにもできません。このスマートフォンのデータは残ります。ほかのスマートフォンは、もう一度承認するまで同期を停止します。';

  @override
  String get syncKeysStartOverAgree => '以前に同期したデータがここでは開けないことを理解しました。';

  @override
  String get syncKeysStartedOverDone => '同期をやり直しました。今すぐ新しい復元コードを作成してください。';

  @override
  String get syncKeysSetAside => 'アカウントのキーを使う';

  @override
  String get syncKeysSetAsideBody =>
      'このスマートフォンのキーは削除されず、別に保管されます。そのあと、ほかのスマートフォンでこのスマートフォンを承認するか、復元コードを入力してください。';

  @override
  String get syncKeysPairWaiting =>
      'すでに同期しているスマートフォンで、「設定」、「暗号化同期のキー」、「スマートフォンを追加」を開いてください。この画面は開いたままにしてください。';

  @override
  String get syncKeysPairCompare =>
      'ほかのスマートフォンにコードが表示されています。このコードと同じ場合だけ、そちらで「はい」と答えてください：';

  @override
  String get syncKeysPaired => 'このスマートフォンで同期データを開けるようになりました。';

  @override
  String get syncKeysAddWaiting => '新しいスマートフォンを待っています。この画面は開いたままにしてください。';

  @override
  String get syncKeysAddNone =>
      '今リクエストしているスマートフォンはありません。新しいスマートフォンでログインし、「ほかのスマートフォンでこのスマートフォンを承認」を選んでください。';

  @override
  String get syncKeysAddWho =>
      '次のスマートフォンが同期データを開こうとしています。たった今、手元のスマートフォンで自分でリクエストした場合だけ選んでください：';

  @override
  String get syncKeysLookAgain => 'もう一度確認';

  @override
  String get syncKeysSameCode => '同じコード。このスマートフォンを追加';

  @override
  String get syncKeysNotSame => 'コードが違う';

  @override
  String get syncKeysAdded => '新しいスマートフォンを追加しました。今後は同期されます。';

  @override
  String syncKeysCompareBody(String code, String device) {
    return '「$device」が同期データを開こうとしています。たった今、手元のスマートフォンで自分でリクエストし、同じコードが表示されている場合だけ「はい」と答えてください：$code';
  }

  @override
  String get syncKeysNotYouPassword =>
      '心当たりがない場合は、パスワードを変更し、知らないスマートフォンは承認しないでください。';

  @override
  String get syncKeysNotYouApple =>
      '心当たりがない場合は、Apple アカウントを保護し（たとえばそこでパスワードを変更するなど）、知らないスマートフォンは承認しないでください。';

  @override
  String get syncKeysNotYouGoogle =>
      '心当たりがない場合は、Google アカウントを保護し（たとえばそこでパスワードを変更するなど）、知らないスマートフォンは承認しないでください。';

  @override
  String get syncKeysNotYouOther =>
      '心当たりがない場合は、ログイン方法を保護し、知らないスマートフォンは承認しないでください。';

  @override
  String get syncKeysStartOverNotNeeded =>
      'このスマートフォンはすでに同期データを開けます。やり直す必要はありません。';

  @override
  String get syncKeysStartOverNothing => 'やり直せる暗号化同期はまだありません。';

  @override
  String get syncKeysStartOverRaced =>
      '同じタイミングで別のスマートフォンがキーを変更しました。ここでは何も変更されていません。戻って、もう一度確認してください。';

  @override
  String get syncKeysStartOverOlderBody =>
      'このスマートフォンでは、使っていた間に同期したデータは引き続き開けます。やり直すと、このスマートフォンが同期をやめた後にほかのスマートフォンが同期したデータはロックされたままになります。このスマートフォンでは開けず、誰もあなたの代わりに開くことはできません。私たちにもできません。ほかのスマートフォンは、もう一度承認するまで同期を停止します。';

  @override
  String get syncKeysStartOverOlderAgree =>
      'ほかのスマートフォンが後から同期したデータは、ここでは開けないことを理解しました。';

  @override
  String get syncKeysPairDiffer =>
      'コードが同じでない場合は、ほかのスマートフォンでは何も承認せず、ここでもう一度始めてください。';

  @override
  String get syncKeysStartAgain => 'もう一度始める';

  @override
  String get syncKeysNotSameNext =>
      '新しいスマートフォンで「もう一度始める」をタップし、ここでもう一度そのスマートフォンを選んでください。';

  @override
  String get syncKeysChanged =>
      'その間にアカウントまたはこのスマートフォンが変わりました。もう一度試す前に、確認し直してください。';

  @override
  String get searchClearTooltip => '検索をクリア';

  @override
  String get zReportPhotoRemove => '写真を削除';

  @override
  String get healthReadNoneHere => 'このスマートフォンでは、これらの健康データの種類をどれも取得できません。';

  @override
  String get startSimpleIntro =>
      'まずはチャットで今日のことを話してみましょう。アプリを使うほど、ここに表示される内容が増えます。';

  @override
  String startHiddenAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$countつの分野は、使い始めるとここに表示されます',
      one: 'あと1つの分野は、使い始めるとここに表示されます',
    );
    return '$_temp0';
  }

  @override
  String get startShowFormer => 'すべてを表示するスタート画面にする';

  @override
  String get startShowSimple => 'シンプルなスタート画面にする';

  @override
  String get correctionValueGone => 'もう存在しない記録';

  @override
  String get ritualTitleMorning => 'あなたの朝';

  @override
  String get ritualTitleEvening => 'あなたの夜';

  @override
  String get ritualCardStart => '使っている分野ごとに一つ、短い質問をします。';

  @override
  String get ritualCardContinue => '前回の続きから始めましょう。';

  @override
  String get ritualQuestionSleep => 'よく眠れましたか？';

  @override
  String get ritualQuestionIntention => '今日いちばん大切なことは何ですか？';

  @override
  String get ritualQuestionMood => '今夜の気分はどうですか？';

  @override
  String get ritualQuestionSpend => '支出や支払いはありましたか？';

  @override
  String get ritualQuestionLearn => '学んだこと、学びたいことはありますか？';

  @override
  String get ritualQuestionDone => '今日は何を終えましたか？';

  @override
  String get ritualQuestionVehicle => '給油や点検など、乗り物のことで何かありますか？';

  @override
  String get ritualQuestionOpen => 'メモしておきたいことはありますか？';

  @override
  String ritualStep(int current, int total) {
    return '質問 $current / $total';
  }

  @override
  String get ritualAnswerHint => 'あなたの答え';

  @override
  String get ritualSend => '送信';

  @override
  String get ritualSkip => 'スキップ';

  @override
  String get ritualNotToday => '今日はやめておく';

  @override
  String get ritualDoneMorning => '今朝はここまでです。';

  @override
  String get ritualDoneEvening => '今夜はここまでです。';

  @override
  String get ritualNothingTaken => 'ここで保存するものはありません。いつでもチャットで話せます。';

  @override
  String get ritualSettled => '今は他に聞くことはありません。';

  @override
  String get ritualSkipped => 'わかりました。また次回に。';

  @override
  String get ritualIsOff => '朝と夜の質問はオフになっています。';

  @override
  String get ritualEnded => 'この質問は少し前に開かれたため、もう答えを受け付けていません。';

  @override
  String get ritualOtherAccount => '今は別のアカウントでログインしているため、ここでは何も保存されません。';

  @override
  String ritualDayNote(String day) {
    return 'これらの答えは $day に記録されます。';
  }

  @override
  String get ritualTurnOff => 'オフにする';

  @override
  String get ritualTurnOn => 'オンにする';

  @override
  String get ritualOffSaid => '朝と夜の質問をオフにしました。設定からオンに戻せます。';

  @override
  String get ritualChoiceNotKept => 'その選択を保存できませんでした。もう一度お試しください。';

  @override
  String get ritualBackToToday => '今日に戻る';

  @override
  String get ritualSettingsTitle => '朝と夜の質問';

  @override
  String get ritualSettingsSub => '朝と夜に今日の画面でいくつか短い質問をします。スキップはいつでも大丈夫です。';

  @override
  String get settingsNoticesTitle => '通知';

  @override
  String get settingsNoticesSub =>
      '設定したリマインダーは時刻どおりに届きます。LifeOSからのお知らせは週に3回までで、夜は届きません。オフにすると何も届きません。';

  @override
  String get settingsNoticesBlocked =>
      'お使いの端末でLifeOSの通知が許可されていません。端末の設定で変更できます。';

  @override
  String get startShowRiver => '一日の流れを表示';

  @override
  String get healthNeedsSignIn =>
      '先にログインしてください。健康データの許可はアカウントに結び付いています。アカウントがなければ、何も確認せず、何も読み取りません。';

  @override
  String healthNeedsPermission(String source) {
    return '先に LifeOS で健康データを許可してください。そのあと、読み取ってよい内容を $source が確認します。';
  }

  @override
  String healthStoreNotHere(String source) {
    return 'このスマートフォンでは $source を使えません。睡眠やワークアウトは、これまでどおり LifeOS に話して記録できます。';
  }

  @override
  String healthStoreNeedsUpdate(String source) {
    return '$source がインストールされていないか、更新が必要です。先に済ませてから、もう一度お試しください。';
  }

  @override
  String get healthStoreGet => 'ストアを開く';

  @override
  String healthSheetFailed(String source) {
    return '$source の許可画面が開きませんでした。何も読み取っていません。';
  }

  @override
  String get importPickerFailed =>
      'ファイルの選択画面またはファイルを開けませんでした。何も変更されていません。もう一度試すか、別のファイルを選んでください。';

  @override
  String get confirmSwitchTitle => '保存前に確認する';

  @override
  String get confirmSwitchSub =>
      'オフにすると、チャットに書いた明確な新しい支出はすぐに保存され、「確認せずに保存しました」と表示されます。元に戻すこともできます。それ以外はこれまでどおり確認します。';

  @override
  String get confirmSwitchCardOff => '明確な支出は確認せずに保存';

  @override
  String get confirmSwitchCardOn => '保存前にまた確認する';

  @override
  String get confirmSwitchSaidOff =>
      'これからは、明確な新しい支出を確認せずに保存します。元に戻すことができ、それ以外は引き続き確認します。設定を戻すには「保存前に確認して」と書いてください。';

  @override
  String get confirmSwitchSaidOn => '保存前に確認します。';

  @override
  String get openChoiceTitle => '選択が残っています';

  @override
  String openChoiceLastCommon(String value) {
    return '最後の共通の値：$value';
  }

  @override
  String get openChoiceNoCommon => '共通の値はまだありません';

  @override
  String get openChoiceKeepBoth => '両方残す';

  @override
  String openChoiceTotalUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0件の記録で選択が残っています。合計には最後の共通の値を使っています';
  }

  @override
  String openChoiceTotalWithout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '$count',
    );
    return '$_temp0件の記録は合計に入っていません：共通の値がありません';
  }

  @override
  String get recordFieldDirection => '方向';

  @override
  String get recordFieldTxType => '取引の種類';

  @override
  String get recordFieldAvgPrice => '平均価格';

  @override
  String get recordFieldOdometerKm => '走行距離計（km）';

  @override
  String get recordFieldEnergyKwh => '電力量（kWh）';

  @override
  String get recordFieldSets => 'セット';

  @override
  String get recordFieldReps => '回数';

  @override
  String get recordFieldAvgHeartRate => '平均心拍数';

  @override
  String get recordFieldMaxHeartRate => '最大心拍数';

  @override
  String get recordFieldHrZoneMinutes => '心拍ゾーンの時間（分）';

  @override
  String get recordFieldDistanceKm => '距離（km）';

  @override
  String get recordFieldZoneMinutes => 'ゾーンの時間（分）';

  @override
  String get recordFieldSodiumMg => 'ナトリウム（mg）';

  @override
  String get recordFieldPotassiumMg => 'カリウム（mg）';

  @override
  String get recordFieldMagnesiumMg => 'マグネシウム（mg）';

  @override
  String get recordFieldOmega3G => 'オメガ3（g）';

  @override
  String get recordFieldIronMg => '鉄（mg）';

  @override
  String get recordFieldVitB12Mcg => 'ビタミンB12（µg）';

  @override
  String get recordFieldVitDIu => 'ビタミンD（IU）';

  @override
  String get recordFieldZincMg => '亜鉛（mg）';

  @override
  String get recordFieldGlycemicLoad => 'グリセミック負荷';

  @override
  String get recordFieldPortionGrams => '分量（g）';

  @override
  String get recordFieldLeftArmCm => '左腕（cm）';

  @override
  String get recordFieldRightArmCm => '右腕（cm）';

  @override
  String get recordFieldLeftThighCm => '左太もも（cm）';

  @override
  String get recordFieldRightThighCm => '右太もも（cm）';

  @override
  String get recordFieldLeftCalfCm => '左ふくらはぎ（cm）';

  @override
  String get recordFieldRightCalfCm => '右ふくらはぎ（cm）';

  @override
  String get recordFieldShouldersCm => '肩（cm）';

  @override
  String get recordFieldLabName => '検査機関';

  @override
  String get recordFieldBurnoutScore => '燃え尽きスコア';

  @override
  String get recordFieldMentalClarity => '頭のさえ';

  @override
  String get recordFieldDeepWorkHours => '集中作業（時間）';

  @override
  String get recordFieldBreathworkMinutes => '呼吸法（分）';

  @override
  String get recordFieldIntakeTiming => '服用のタイミング';

  @override
  String get recordFieldScheduledTimes => '予定時刻（複数）';

  @override
  String get recordFieldIsCyclic => '周期的に服用';

  @override
  String get recordFieldCycleDaysOn => '服用する日数';

  @override
  String get recordFieldCycleDaysOff => '休む日数';

  @override
  String get recordFieldScheduledTime => '予定時刻';

  @override
  String get recordFieldIsTaken => '服用済み';

  @override
  String get recordFieldCompletedDaysJson => '完了した日';

  @override
  String get recordFieldScore => 'スコア';
}
