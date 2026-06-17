import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/data/database/app_database.dart' show FinanceTransactionData;
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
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
  // Bugün — gerçek işlemler (Drift). Diğer pill'ler dedicated ekrana gider.
  // ════════════════════════════════════════════════════════════════════

  Widget _todayTimeline(BuildContext context) {
    final txAsync = ref.watch(todayTransactionsProvider);
    final symbol = ref.watch(currencySymbolProvider).valueOrNull ?? r'$';
    return txAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child:
            Center(child: CircularProgressIndicator(color: LifeTokens.accent)),
      ),
      error: (e, _) => const SizedBox.shrink(),
      data: (txs) {
        if (txs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            alignment: Alignment.center,
            child: Text('Bugün için işlem yok.',
                style: LifeType.body(context)
                    .copyWith(color: LifeTokens.inkTertiary)),
          );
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
    final isIncome = tx.type == 'income' || tx.type == 'saving';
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
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LifeTokens.bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: LifeTokens.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(l10n.financeHubSheetTitle,
                    style: LifeType.h2(context).copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text(
                    l10n.financeHubSheetSubtitle,
                    style: LifeType.caption(context)),
                const SizedBox(height: LifeTokens.space4),

                Text(l10n.financeSectionQuickTransaction,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.add, l10n.financeHubQuickEntryTitle,
                    l10n.financeHubQuickEntrySub,
                    '/finance/quick-entry'),

                const SizedBox(height: LifeTokens.space5),
                Text(l10n.financeSectionFinanceTemplates,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.pie_chart_outline,
                    l10n.financeHubBudgetSystemsTitle,
                    l10n.financeHubBudgetSystemsSub,
                    '/templates/library/budget'),
                _sheetRow(ctx, Icons.show_chart,
                    l10n.financeHubInvestmentStrategiesTitle,
                    l10n.financeHubInvestmentStrategiesSub,
                    '/templates/library/investment'),
                _sheetRow(ctx, Icons.payments_outlined,
                    l10n.financeHubDebtPlansTitle,
                    l10n.financeHubDebtPlansSub,
                    '/templates/library/debt'),

                const SizedBox(height: LifeTokens.space5),
                Text(l10n.financeSectionManagement, style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.account_balance_wallet,
                    l10n.financeHubPortfolioMgmtTitle, l10n.financeHubPortfolioMgmtSub, '/finance/portfolio'),
                _sheetRow(ctx, Icons.savings_outlined, l10n.financePillBudget,
                    l10n.financeHubBudgetSub, '/finance/budget'),
                _sheetRow(ctx, Icons.flag, l10n.financePillGoals,
                    l10n.financeHubGoalsSub, '/finance/goals'),
                _sheetRow(ctx, Icons.subscriptions_outlined,
                    l10n.financePillSubscriptions, l10n.financeHubSubscriptionsSub,
                    '/finance/subscriptions'),
                _sheetRow(ctx, Icons.rule, l10n.financeHubRulesTitle,
                    l10n.financeHubRulesSub, '/settings/finance-rules',
                    isLast: true),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sheetRow(BuildContext context, IconData icon, String title,
      String sub, String route,
      {bool isLast = false}) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        context.push(route);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isLast ? Colors.transparent : LifeTokens.line,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: LifeTokens.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: LifeType.body(context)
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(sub, style: LifeType.caption(context)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                color: LifeTokens.inkTertiary, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _hero(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final netWorth = ref.watch(netWorthProvider).valueOrNull ?? 0;
    final symbol = ref.watch(currencySymbolProvider).valueOrNull ?? r'$';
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
