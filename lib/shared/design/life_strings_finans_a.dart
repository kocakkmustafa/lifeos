// LIFE-UI-05 — Finans A (Finans ana, Hareketler, Bütçe, Hedefler, Portföy,
// Abonelikler, Yaklaşan ödemeler) metinleri.
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek. Kaynak: tuval Finans, Finans1..5.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsFinansA on LifeStrings {
  String _f(String t, String e) => tr ? t : e;

  // Başlıklar
  String get finTitle => _f('Finans', 'Finance');
  String get finTransactions => _f('Hareketler', 'Transactions');
  String get finBudgetTitle => _f('Bütçe', 'Budget');
  String get finGoalsTitle => _f('Hedefler', 'Goals');
  String get finPortfolioTitle => _f('Portföy', 'Portfolio');
  String get finSubsTitle => _f('Abonelikler', 'Subscriptions');
  String get finUpcomingTitle => _f('Yaklaşan ödemeler', 'Upcoming payments');
  String get finTxDetailTitle => _f('Hareket', 'Transaction');
  String get finCategoryTitle => _f('Kategori', 'Category');
  String get finGoalDetailTitle => _f('Hedef', 'Goal');
  String get finAssetDetailTitle => _f('Varlık', 'Asset');

  // Ortak
  String get finLoadError => _f('Yüklenemedi.', 'Could not load.');
  String get finSeeAll => _f('Tümü', 'See all');
  String get finIncome => _f('Gelir', 'Income');
  String get finExpense => _f('Gider', 'Expense');
  String get finSectionsLabel => _f('Bölümler', 'Sections');
  String get finRulesRow => _f('Kategori kuralları', 'Category rules');
  String get finCashflowRow => _f('Nakit akışı', 'Cash flow');
  String get finTplBudget => _f('Bütçe sistemleri', 'Budget systems');
  String get finTplInvest =>
      _f('Yatırım stratejileri', 'Investment strategies');
  String get finTplDebt => _f('Borç ödeme planları', 'Debt payoff plans');
  String get finRemaining => _f('Kalan', 'Remaining');
  String get finOver => _f('Aşım', 'Over');

  // Finans ana
  String finMonthRemaining(String month) =>
      _f('$month · kalan', '$month · remaining');
  String get finLastMonthSameDay =>
      _f('Geçen ay, aynı gün', 'Last month, same day');
  String finLessThanLast(String amount) => _f(
    '↓ Geçen aya göre $amount daha az harcadın',
    '↓ $amount less than last month so far',
  );
  String finMoreThanLast(String amount) => _f(
    '↑ Geçen aya göre $amount daha fazla harcadın',
    '↑ $amount more than last month so far',
  );
  String get finNoMonthActivity =>
      _f('Bu ay henüz hareket yok.', 'No activity this month yet.');
  String get finDueTitle => _f('Vadesi gelenler', 'Due now');
  String get finDueConfirm => _f('Onayla', 'Confirm');
  String get finDueSkip => _f('Atla', 'Skip');
  String finDueLogged(String title) =>
      _f('$title deftere işlendi.', '$title was logged.');
  String get finGoalsSection =>
      _f('Tasarruf ve yatırım hedefleri', 'Savings and investment goals');
  String get finNoGoals => _f('Henüz hedef yok.', 'No goals yet.');
  String finLastMonthHeader(String month, String total) =>
      _f('Geçen ay · $month · $total', 'Last month · $month · $total');
  String get finReflectTag => _f('Hafta sonu yansıması', 'Weekend reflection');
  String finReflectText(String total, String top) => _f(
    'Bu hafta $total harcadın; en büyük pay $top.',
    'You spent $total this week; the largest share was $top.',
  );
  String get finToday => _f('Bugün', 'Today');
  String get finYesterday => _f('Dün', 'Yesterday');
  String get finNoTxToday =>
      _f('Bugün henüz hareket yok.', 'No transactions today yet.');

  // Yaklaşan ödemeler
  String finUpcomingHeader(String total) =>
      _f('Yaklaşan ödemeler · $total', 'Upcoming payments · $total');
  String get finNoUpcoming =>
      _f('Bu ay yaklaşan ödeme yok.', 'No upcoming payments this month.');
  String finRemainingPayments(String month) =>
      _f('$month · kalan ödemeler', '$month · payments left');
  String finPaymentsCount(int n) => _f('$n ödeme', '$n payments');
  String get finDueGroup => _f('Vadesi gelen', 'Due');
  String get finThisMonth => _f('Bu ay', 'This month');
  String get finNoPayments => _f('Henüz ödeme yok.', 'No payments yet.');
  String get finDueToday => _f('bugün', 'today');

  // Hareketler
  String finMonthRange(String month, int from, int to) =>
      _f('$month · $from–$to', '$month · $from–$to');
  String finNetLine(String income, String rest) =>
      _f('Gelir $income · kalan $rest', 'Income $income · left $rest');
  String get finNoTxMonth =>
      _f('Bu ayda henüz hareket yok.', 'No transactions this month yet.');
  String get finTypeExpense => _f('Gider', 'Expense');
  String get finTypeIncome => _f('Gelir', 'Income');
  String get finTypeSavings => _f('Tasarruf', 'Savings');
  String get finTypeTransfer => _f('Aktarım', 'Transfer');
  String get finTypeRecord => _f('Kayıt', 'Record');
  String get finKvType => _f('Tür', 'Type');
  String get finKvNote => _f('Not', 'Note');
  String get finKvDate => _f('Tarih', 'Date');
  String get finKvTime => _f('Saat', 'Time');
  String get finBudgetImpact => _f('Bütçeye etkisi', 'Budget impact');
  String finBudgetLeft(String amount) =>
      _f('Bu ay $amount kaldı', '$amount left this month');
  String finBudgetOverBy(String amount) =>
      _f('$amount aşıldı', 'Over by $amount');

  // Bütçe
  String finBudgetMonth(String month) => _f('$month bütçesi', '$month budget');
  String finBudgetOfLimit(String limit) => _f('/ $limit', 'of $limit');
  String finBudgetSpentPct(int pct, int day, int dayPct) => _f(
    '%$pct harcandı · ayın $day. günü (%$dayPct)',
    '$pct% spent · day $day of the month ($dayPct%)',
  );
  String get finBudgetTag => _f('Bütçe', 'Budget');
  String finBudgetOverText(String cat, String amount) =>
      _f('$cat bütçesi $amount aşıldı.', '$cat is $amount over budget.');
  String get finBudgetCategories => _f('Kategoriler', 'Categories');
  String get finNoBudgets => _f('Henüz bütçe yok.', 'No budgets yet.');
  String get finMethodFlat => _f('Sabit limit', 'Flat limits');
  String get finMethod503020 => _f('50/30/20', '50/30/20');
  String get finMethodZero => _f('Sıfır tabanlı', 'Zero-based');
  String get finMethodLabel => _f('Bütçe yöntemi', 'Budget method');
  String get finNoIncomeNote => _f(
    'Bu ay gelir kaydı yok; hedef hesaplanamıyor.',
    'No income recorded this month; no target can be computed.',
  );
  String get finAllAssigned =>
      _f('Gelirin tamamı kategorilere dağıtılmış.', 'All income is assigned.');
  String finUnassigned(String amount) =>
      _f('Dağıtılmamış: $amount', 'Unassigned: $amount');
  String finOverAssigned(String amount) =>
      _f('Gelirden fazla dağıtılmış: $amount', 'Over-assigned by $amount');
  String get finNeeds => _f('İhtiyaçlar', 'Needs');
  String get finWants => _f('İstekler', 'Wants');
  String get finSavingsBucket => _f('Birikim', 'Savings');
  String finOverPctLine(int pct, String amount) =>
      _f('↑ %$pct · $amount aşıldı', '↑ $pct% · $amount over');
  String finPctLine(int pct) => _f('%$pct', '$pct%');

  // Kategori ayrıntısı
  String finCategoryHeader(String cat, String month) => '$cat · $month';
  String get finWeekly => _f('Haftalık', 'Weekly');
  String finWeekShort(int n) => _f('$n. hf', 'w$n');
  String get finTopMerchants => _f('En çok', 'Most');
  String finPurchases(int n) => _f('$n alışveriş', '$n purchases');
  String finWeeklyChart(String cat) =>
      _f('$cat haftalık harcama grafiği', '$cat weekly spending chart');
  String get finNoCategoryTx => _f(
    'Bu kategoride bu ay hareket yok.',
    'No transactions in this category this month.',
  );

  // Hedefler
  String get finTotalGoalProgress =>
      _f('Toplam hedef ilerlemesi', 'Total goal progress');
  String finGoalsSummary(int n, String monthly) => monthly.isEmpty
      ? _f('$n hedef', '$n goals')
      : _f('$n hedef · aylık $monthly katkı', '$n goals · $monthly a month');
  String finGoalsAvg(int n) =>
      _f('$n hedefin ortalaması', 'Average of $n goals');
  String get finYourGoals => _f('Hedeflerin', 'Your goals');
  String get finEtaDone => _f('Hedefe ulaşıldı.', 'Goal reached.');
  String finEtaAt(String when) =>
      _f('Bu hızla $when civarında tamam', 'At this pace, done around $when');
  String get finEtaNone => _f(
    'Aylık katkı yok; tahmin yapılamıyor.',
    'No monthly contribution; no estimate.',
  );
  String get finMonthlyContribution =>
      _f('Aylık katkı', 'Monthly contribution');
  String get finEstimatedEnd => _f('Tahmini bitiş', 'Estimated finish');
  String get finTargetDate => _f('Hedef tarihi', 'Target date');
  String get finNeededPerMonth =>
      _f('Hedef tarihe kadar ayda gerekir', 'Needed per month to hit the date');

  // Portföy
  String get finNetWorth => _f('Net değer', 'Net worth');
  String finAssetsCount(int n) => _f('$n varlık', '$n assets');
  String get finAllocation => _f('Dağılım', 'Allocation');
  String get finHoldings => _f('Varlıklar', 'Holdings');
  String get finNoAssets => _f('Henüz varlık yok.', 'No assets yet.');
  String get finShare => _f('Portföydeki payı', 'Share of portfolio');
  String get finQuantity => _f('Miktar', 'Quantity');
  String get finAvgCost => _f('Ortalama maliyet', 'Average cost');
  String get finTotalCost => _f('Toplam maliyet', 'Total cost');
  String get finVsCost => _f('Maliyete göre', 'Versus cost');
  String get finPricesDelayed =>
      _f('Fiyatlar gecikmeli olabilir.', 'Prices may be delayed.');
  String get finValuesUserEntered => _f(
    'Değerler senin girdiğin bilgilere dayanır.',
    'Values are based on what you entered.',
  );

  // Abonelikler
  String get finMonthlyTotal =>
      _f('Aylık toplam (yaklaşık)', 'Monthly total (approx.)');
  String finSubsSummary(int n, String yearly) => _f(
    '$n abonelik · yılda ≈ $yearly',
    '$n subscriptions · ≈ $yearly a year',
  );
  String get finNoSubs => _f('Henüz abonelik yok.', 'No subscriptions yet.');
  String get finSubsList => _f('Abonelikler', 'Subscriptions');
  String get finDueBadge => _f('Vadesi geldi', 'Due');
  String finNextCharge(String date) => _f('sonraki: $date', 'next: $date');
  String get finPerMonth => _f('/ay', '/mo');
  String get finPerYear => _f('/yıl', '/yr');
  String get finKindSubscription => _f('Abonelik', 'Subscription');
  String get finKindBill => _f('Fatura', 'Bill');
  String get finKindRent => _f('Kira', 'Rent');
  String get finKindSalary => _f('Maaş', 'Salary');
}
