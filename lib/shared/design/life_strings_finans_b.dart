// LIFE-UI-05 — Finans-B ekranları (Finans kaydı geçidi, Kategori kuralları,
// Nakit akışı tahmini) metinleri.
//
// Metinler ARB'dedir (`lifeStrings*` anahtarları, 14 dil). Kaynak: tuval Finans6, Finans7.
//
// DÜRÜSTLÜK: sohbet bugün yalnız gider/gelir işlemi yazar. Bu yüzden yalnız
// Finans kaydı geçidi "Sohbette ekle" der (chatAdd); kural ve tahmin
// ekranları "Sohbette sor" (chatAsk) kullanır ve bir şey vaat etmez.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsFinansB on LifeStrings {
  // ── Finans kaydı (geçit) ──────────────────────────────────────────
  String get financeRecordTitle => l10n.lifeTextFinanceRecordTitle;
  String get financeRecordTag => l10n.lifeTextFinanceRecordTag;
  String get financeRecordHow => l10n.lifeTextFinanceRecordHow;
  String get financeRecordPendingTitle =>
      l10n.lifeTextFinanceRecordPendingTitle;
  String get financeRecordPendingNote =>
      l10n.lifeTextFinanceRecordPendingNote;
  String get financeRecordResume => l10n.lifeTextFinanceRecordResume;
  String get financeRecordRetry => l10n.lifeTextFinanceRecordRetry;
  String get financeTypeExpense => l10n.financeEntryNounExpense;
  String get financeTypeIncome => l10n.captureTypeIncome;
  String get financeTypeSavings => l10n.financeEntryNounSavings;

  // ── Kategori kuralları ────────────────────────────────────────────
  String get financeRulesScreenTitle => l10n.lifeTextFinanceRulesScreenTitle;
  String get financeRulesIntro => l10n.lifeTextFinanceRulesIntro;
  String financeRulesActiveCount(int active, int total) =>
      l10n.lifeTextFinanceRulesActiveCount(active, total);
  String get financeRulesEmpty => l10n.lifeTextFinanceRulesEmpty;
  String get financeRulesOpContains => l10n.lifeTextFinanceRulesOpContains;
  String get financeRulesOpEquals => l10n.lifeTextFinanceRulesOpEquals;
  String get financeRulesOpStartsWith =>
      l10n.lifeTextFinanceRulesOpStartsWith;
  String get financeRulesClearsCategory =>
      l10n.lifeTextFinanceRulesClearsCategory;
  String financeRulesPriority(int p) => l10n.lifeTextFinanceRulesPriority(p);
  String get financeRulesOn => l10n.lifeTextFinanceRulesOn;
  String get financeRulesOff => l10n.settingsMentorNoticeOff;

  // ── Nakit akışı ───────────────────────────────────────────────────
  String get cashflowScreenTitle => l10n.lifeTextCashflowScreenTitle;
  String get cashflowBeta => l10n.lifeTextCashflowBeta;
  String get cashflowWeeklyOutTitle => l10n.lifeTextCashflowWeeklyOutTitle;
  String cashflowWeekLabel(int n) => l10n.lifeTextCashflowWeekLabel(n);
  String cashflowChartSemantics(String summary) =>
      l10n.lifeTextCashflowChartSemantics(summary);
  String get cashflowInsightTag => l10n.lifeStringsInsightTag;
  String cashflowInsightPeak(int week, String amount) =>
      l10n.lifeTextCashflowInsightPeak(week, amount);
}
