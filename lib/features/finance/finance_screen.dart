import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/data/database/app_database.dart' show FinanceTransactionData;
import 'package:lifeos/features/finance/domain/recurring_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/hub_sheet.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance` — Claude Design V2 (REFACTORED).
///
/// Pill nav sayfa değiştirmez — alt liste değişir. Bugün'de ödeme bildirimleri,
/// Portföy'de varlık listesi, Bütçe'de kategori-bazlı harcamalar, Hedefler'de
/// ilerleme, Abonelikler'de aktif/iptal, Haberler'de günlük gelişmeler.
class FinanceScreen extends ConsumerStatefulWidget {
  const FinanceScreen({super.key});

  @override
  ConsumerState<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends ConsumerState<FinanceScreen> {
  int _pill = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pills = [
      l10n.financePillToday,
      l10n.financePillPortfolio,
      l10n.financePillBudget,
      l10n.financePillGoals,
      l10n.financePillSubscriptions,
    ];
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.financeTopBarHome,
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _hero(context),
          const SizedBox(height: LifeTokens.space5),
          _dueCard(context),
          PillNav(
            items: pills,
            selectedIndex: _pill,
            onChanged: (i) {
              setState(() => _pill = i);
              switch (i) {
                case 1:
                  context.go('/finance/portfolio');
                case 2:
                  context.go('/finance/budget');
                case 3:
                  context.go('/finance/goals');
                case 4:
                  context.go('/finance/subscriptions');
                default:
                  break;
              }
            },
          ),
          const SizedBox(height: LifeTokens.space4),
          _todayTimeline(context),
          const SizedBox(height: LifeTokens.space4),
          Align(
            alignment: Alignment.centerLeft,
            child: ChipAtom(
              label: l10n.financeAddTransactionTemplateChip,
              accent: true,
              leading: Icons.add,
              onTap: () => _openHubSheet(context),
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════
  // Vadesi gelenler (v2 L4.1) — tek-dokunuş Onayla/Atla. SESSİZ otomatik
  // kayıt YOK: her tekrar kullanıcı kararıyla deftere düşer. Boşken hiç
  // görünmez.
  // ════════════════════════════════════════════════════════════════════

  Widget _dueCard(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final due = ref.watch(dueSubscriptionsProvider).value ?? const [];
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    if (due.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: LifeTokens.space5),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.financeDueTitle, style: LifeType.sectionLabel(context)),
          for (final s in due)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.title,
                            style:
                                LifeType.h2(context).copyWith(fontSize: 15),
                            overflow: TextOverflow.ellipsis),
                        Text('$symbol${s.amount.toStringAsFixed(0)}',
                            style: LifeType.caption(context)
                                .copyWith(fontSize: 12)),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => _skipDue(s),
                    child: Text(l10n.financeDueSkip,
                        style: LifeType.body(context).copyWith(
                            fontSize: 13, color: LifeTokens.inkSecondary)),
                  ),
                  TextButton(
                    onPressed: () => _confirmDue(s),
                    child: Text(l10n.financeDueConfirm,
                        style: LifeType.body(context).copyWith(
                            fontSize: 13,
                            color: LifeTokens.accent,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmDue(SubscriptionView s) async {
    final l10n = AppLocalizations.of(context)!;
    await ref.read(recurringServiceProvider).confirm(s);
    ref.invalidate(dueSubscriptionsProvider);
    ref.invalidate(todayTransactionsProvider);
    ref.invalidate(subscriptionsProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.financeDueLoggedSnack(s.title))),
    );
  }

  Future<void> _skipDue(SubscriptionView s) async {
    await ref.read(recurringServiceProvider).skip(s);
    ref.invalidate(dueSubscriptionsProvider);
    ref.invalidate(subscriptionsProvider);
  }

  // ════════════════════════════════════════════════════════════════════
  // Bugün — gerçek işlemler (Drift). Diğer pill'ler dedicated ekrana gider.
  // ════════════════════════════════════════════════════════════════════

  Widget _todayTimeline(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final txAsync = ref.watch(todayTransactionsProvider);
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    return txAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child:
            Center(child: CircularProgressIndicator(color: LifeTokens.accent)),
      ),
      error: (e, _) => const SizedBox.shrink(),
      data: (txs) {
        if (txs.isEmpty) {
          return EmptyState(message: l10n.financeTodayNoTransactions);
        }
        return Column(
          children: [
            for (var i = 0; i < txs.length; i++)
              _txRow(context, txs[i], symbol, last: i == txs.length - 1),
          ],
        );
      },
    );
  }

  Widget _txRow(BuildContext context, FinanceTransactionData tx, String symbol,
      {required bool last}) {
    // Toleranslı okuma: eski AI kayıtları 'saving' (tekil) yazmıştı; kanonik
    // set 'savings'. Görüntü katmanı ikisini de pozitif akış sayar.
    const positive = {'income', 'saving', 'savings', 'investment_allocation'};
    final isIncome = positive.contains(tx.type);
    final sign = isIncome ? '+' : '-';
    final color = isIncome ? LifeTokens.success : LifeTokens.danger;
    final t = tx.createdAt.toLocal();
    final time =
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    return TimelineRow(
      time: time,
      title: tx.category,
      detail: tx.note.isEmpty ? tx.type : tx.note,
      trailing: '$sign$symbol${tx.amount.round()}',
      trailingColor: color,
      showBottomBorder: last,
    );
  }

  // ════════════════════════════════════════════════════════════════════
  // "+ İşlem / Şablon ekle" tek buton bottom sheet.
  // ════════════════════════════════════════════════════════════════════

  void _openHubSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showHubSheet(
      context,
      title: l10n.financeHubSheetTitle,
      subtitle: l10n.financeHubSheetSubtitle,
      children: [
        Text(l10n.financeSectionQuickTransaction,
            style: LifeType.sectionLabel(context)),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.add,
          title: l10n.financeHubQuickEntryTitle,
          subtitle: l10n.financeHubQuickEntrySub,
          route: '/finance/quick-entry',
        ),

        const SizedBox(height: LifeTokens.space5),
        Text(l10n.financeSectionFinanceTemplates,
            style: LifeType.sectionLabel(context)),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.pie_chart_outline,
          title: l10n.financeHubBudgetSystemsTitle,
          subtitle: l10n.financeHubBudgetSystemsSub,
          route: '/templates/library/budget',
        ),
        HubSheetRow(
          icon: Icons.show_chart,
          title: l10n.financeHubInvestmentStrategiesTitle,
          subtitle: l10n.financeHubInvestmentStrategiesSub,
          route: '/templates/library/investment',
        ),
        HubSheetRow(
          icon: Icons.payments_outlined,
          title: l10n.financeHubDebtPlansTitle,
          subtitle: l10n.financeHubDebtPlansSub,
          route: '/templates/library/debt',
        ),

        const SizedBox(height: LifeTokens.space5),
        Text(l10n.financeSectionManagement,
            style: LifeType.sectionLabel(context)),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.account_balance_wallet,
          title: l10n.financeHubPortfolioMgmtTitle,
          subtitle: l10n.financeHubPortfolioMgmtSub,
          route: '/finance/portfolio',
        ),
        HubSheetRow(
          icon: Icons.savings_outlined,
          title: l10n.financePillBudget,
          subtitle: l10n.financeHubBudgetSub,
          route: '/finance/budget',
        ),
        HubSheetRow(
          icon: Icons.flag,
          title: l10n.financePillGoals,
          subtitle: l10n.financeHubGoalsSub,
          route: '/finance/goals',
        ),
        HubSheetRow(
          icon: Icons.subscriptions_outlined,
          title: l10n.financePillSubscriptions,
          subtitle: l10n.financeHubSubscriptionsSub,
          route: '/finance/subscriptions',
        ),
        HubSheetRow(
          icon: Icons.rule,
          title: l10n.financeHubRulesTitle,
          subtitle: l10n.financeHubRulesSub,
          route: '/settings/finance-rules',
          isLast: true,
        ),
      ],
    );
  }

  Widget _hero(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final netWorth = ref.watch(netWorthProvider).value ?? 0;
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.financeHeroNetWorthLabel,
            style: LifeType.sectionLabel(context)),
        const SizedBox(height: 4),
        Text('$symbol${_fmt(netWorth)}', style: LifeType.numLarge(context)),
      ],
    );
  }

  static String _fmt(double n) {
    final s = n.round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
