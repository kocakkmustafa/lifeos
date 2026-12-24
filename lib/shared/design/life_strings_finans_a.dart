// LIFE-UI-05 — Finans A (Finans ana, Hareketler, Bütçe, Hedefler, Portföy,
// Abonelikler, Yaklaşan ödemeler) metinleri.
//
// Metinler ARB'dedir (`lifeStrings*` anahtarları, 14 dil). Kaynak: tuval Finans, Finans1..5.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsFinansA on LifeStrings {
  // Başlıklar
  String get finTitle => l10n.finance;
  String get finTransactions => l10n.lifeTextFinTransactions;
  String get finBudgetTitle => l10n.budget;
  String get finGoalsTitle => l10n.goals;
  String get finPortfolioTitle => l10n.financePillPortfolio;
  String get finSubsTitle => l10n.financePillSubscriptions;
  String get finUpcomingTitle => l10n.lifeTextFinUpcomingTitle;
  String get finTxDetailTitle => l10n.lifeTextFinTxDetailTitle;
  String get finCategoryTitle => l10n.lifeGoalCategory;
  String get finGoalDetailTitle => l10n.onboardingHealthSummaryGoal;

  // Ortak
  String get finLoadError => l10n.lifeTextFinLoadError;
  String get finSeeAll => l10n.lifeTextFinSeeAll;
  String get finIncome => l10n.captureTypeIncome;
  String get finExpense => l10n.financeEntryNounExpense;
  String get finSectionsLabel => l10n.lifeTextFinSectionsLabel;
  String get finRulesRow => l10n.lifeTextFinRulesRow;
  String get finCashflowRow => l10n.lifeTextFinCashflowRow;
  String get finTplBudget => l10n.financeHubBudgetSystemsTitle;
  String get finTplInvest => l10n.financeHubInvestmentStrategiesTitle;
  String get finTplDebt => l10n.financeHubDebtPlansTitle;
  String get finRemaining => l10n.lifeTextFinRemaining;
  String get finOver => l10n.lifeTextFinOver;

  // Finans ana
  String finMonthRemaining(String month) =>
      l10n.lifeTextFinMonthRemaining(month);
  String get finLastMonthSameDay => l10n.lifeTextFinLastMonthSameDay;
  String finLessThanLast(String amount) =>
      l10n.lifeTextFinLessThanLast(amount);
  String finMoreThanLast(String amount) =>
      l10n.lifeTextFinMoreThanLast(amount);
  String get finNoMonthActivity => l10n.lifeTextFinNoMonthActivity;
  String get finDueTitle => l10n.lifeTextFinDueTitle;
  String get finDueConfirm => l10n.sysRecoveryConfirm;
  String get finDueSkip => l10n.financeDueSkip;
  String finDueLogged(String title) => l10n.lifeTextFinDueLogged(title);
  String get finGoalsSection => l10n.lifeTextFinGoalsSection;
  String get finNoGoals => l10n.lifeTextFinNoGoals;
  String finLastMonthHeader(String month, String total) =>
      l10n.lifeTextFinLastMonthHeader(month, total);
  String get finReflectTag => l10n.lifeTextFinReflectTag;
  String finReflectText(String total, String top) =>
      l10n.lifeTextFinReflectText(total, top);
  String get finToday => l10n.today;
  String get finYesterday => l10n.lifeTextFinYesterday;
  String get finNoTxToday => l10n.lifeTextFinNoTxToday;

  // Yaklaşan ödemeler
  String finUpcomingHeader(String total) =>
      l10n.lifeTextFinUpcomingHeader(total);
  String get finNoUpcoming => l10n.lifeTextFinNoUpcoming;
  String finRemainingPayments(String month) =>
      l10n.lifeTextFinRemainingPayments(month);
  String finPaymentsCount(int n) => l10n.lifeTextFinPaymentsCount(n);
  String get finDueGroup => l10n.lifeTextFinDueGroup;
  String get finThisMonth => l10n.memoryPeriodThisMonth;
  String get finNoPayments => l10n.lifeTextFinNoPayments;
  String get finDueToday => l10n.educationAnalyticsLegendToday;

  // Hareketler
  String finMonthRange(String month, int from, int to) =>
      l10n.lifeTextFinMonthRange(month, from, to);
  String finNetLine(String income, String rest) =>
      l10n.lifeTextFinNetLine(income, rest);
  String get finNoTxMonth => l10n.lifeTextFinNoTxMonth;
  String get finTypeExpense => l10n.financeEntryNounExpense;
  String get finTypeIncome => l10n.captureTypeIncome;
  String get finTypeSavings => l10n.financeEntryNounSavings;
  String get finTypeTransfer => l10n.lifeTextFinTypeTransfer;
  String get finTypeRecord => l10n.financeEntryNounRecord;
  String get finKvType => l10n.onboardingFinanceAssetFieldType;
  String get finKvNote => l10n.categoriesFieldNote;
  String get finKvDate => l10n.financeQuickFieldDate;
  String get finKvTime => l10n.aiSourceFieldTime;
  String get finBudgetImpact => l10n.lifeTextFinBudgetImpact;
  String finBudgetLeft(String amount) => l10n.lifeTextFinBudgetLeft(amount);
  String finBudgetOverBy(String amount) =>
      l10n.lifeTextFinBudgetOverBy(amount);

  // Bütçe
  String finBudgetMonth(String month) => l10n.lifeTextFinBudgetMonth(month);
  String finBudgetOfLimit(String limit) =>
      l10n.lifeTextFinBudgetOfLimit(limit);
  String finBudgetSpentPct(int pct, int day, int dayPct) =>
      l10n.lifeTextFinBudgetSpentPct(pct, day, dayPct);
  String get finBudgetTag => l10n.budget;
  String finBudgetOverText(String cat, String amount) =>
      l10n.lifeTextFinBudgetOverText(cat, amount);
  String get finBudgetCategories => l10n.settingsRowCategoriesTitle;
  String get finNoBudgets => l10n.lifeTextFinNoBudgets;
  String get finMethodFlat => l10n.lifeTextFinMethodFlat;
  String get finMethod503020 => l10n.lifeTextFinMethod503020;
  String get finMethodZero => l10n.lifeTextFinMethodZero;
  String get finMethodLabel => l10n.lifeTextFinMethodLabel;
  String get finNoIncomeNote => l10n.lifeTextFinNoIncomeNote;
  String get finAllAssigned => l10n.lifeTextFinAllAssigned;
  String finUnassigned(String amount) => l10n.lifeTextFinUnassigned(amount);
  String finOverAssigned(String amount) =>
      l10n.lifeTextFinOverAssigned(amount);
  String get finNeeds => l10n.financeBudgetCatNeeds;
  String get finWants => l10n.financeBudgetCatWants;
  String get finSavingsBucket => l10n.financeBudgetCatSavings;
  String finOverPctLine(int pct, String amount) =>
      l10n.lifeTextFinOverPctLine(pct, amount);
  String finPctLine(int pct) => l10n.lifeTextFinPctLine(pct);

  // Kategori ayrıntısı
  String finCategoryHeader(String cat, String month) => '$cat · $month';
  String get finWeekly => l10n.onboardingFinancePayWeekly;
  String finWeekShort(int n) => l10n.lifeTextFinWeekShort(n);
  String get finTopMerchants => l10n.lifeTextFinTopMerchants;
  String finPurchases(int n) => l10n.lifeTextFinPurchases(n);
  String finWeeklyChart(String cat) => l10n.lifeTextFinWeeklyChart(cat);
  String get finNoCategoryTx => l10n.lifeTextFinNoCategoryTx;

  // Hedefler
  String get finTotalGoalProgress => l10n.lifeTextFinTotalGoalProgress;
  String finGoalsSummary(int n, String monthly) => monthly.isEmpty
      ? l10n.lifeTextFinGoalsCount(n)
      : '${l10n.lifeTextFinGoalsCount(n)} · '
            '${l10n.lifeTextFinGoalsMonthly(monthly)}';
  String finGoalsAvg(int n) => l10n.lifeTextFinGoalsAvg(n);
  String get finYourGoals => l10n.brainSetupGoalsLabel;
  String get finEtaDone => l10n.lifeTextFinEtaDone;
  String finEtaAt(String when) => l10n.lifeTextFinEtaAt(when);
  String get finEtaNone => l10n.lifeTextFinEtaNone;
  String get finMonthlyContribution => l10n.financeGoalsFieldMonthly;
  String get finEstimatedEnd => l10n.lifeTextFinEstimatedEnd;
  String get finTargetDate => l10n.lifeTextFinTargetDate;
  String get finNeededPerMonth => l10n.lifeTextFinNeededPerMonth;

  // Portföy
  String get finNetWorth => l10n.lifeFreedomNetWorth;
  String finAssetsCount(int n) => l10n.lifeTextFinAssetsCount(n);
  String get finAllocation => l10n.lifeTextFinAllocation;
  String get finHoldings => l10n.lifeTextFinHoldings;
  String get finNoAssets => l10n.lifeTextFinNoAssets;
  String get finShare => l10n.lifeTextFinShare;
  String get finQuantity => l10n.lifeTextFinQuantity;
  String get finAvgCost => l10n.lifeTextFinAvgCost;
  String get finTotalCost => l10n.lifeTextFinTotalCost;
  String get finVsCost => l10n.lifeTextFinVsCost;
  String get finPricesDelayed => l10n.lifeTextFinPricesDelayed;
  String get finValuesUserEntered => l10n.lifeTextFinValuesUserEntered;

  // Abonelikler
  String get finMonthlyTotal => l10n.lifeTextFinMonthlyTotal;
  String finSubsSummary(int n, String yearly) =>
      l10n.lifeTextFinSubsSummary(n, yearly);
  String get finNoSubs => l10n.lifeTextFinNoSubs;
  String get finSubsList => l10n.financePillSubscriptions;
  String get finDueBadge => l10n.lifeTextFinDueBadge;
  String finNextCharge(String date) => l10n.lifeTextFinNextCharge(date);
  String get finPerMonth => l10n.lifeTextFinPerMonth;
  String get finPerYear => l10n.lifeTextFinPerYear;
  String get finKindSubscription => l10n.financeSubKindSubscription;
  String get finKindBill => l10n.captureTypeBill;
  String get finKindRent => l10n.financeSubKindRent;
  String get finKindSalary => l10n.financeSubKindSalary;
}
