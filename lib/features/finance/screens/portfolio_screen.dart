import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/portfolio` — Claude Design V2.
///
/// 1:1 port of `Finance Details.html` → screen-portfolio: big mono net
/// value · 30-day trend sparkline · italic AI line · 5-segment allocation
/// bar · holdings list · 2x2 monthly summary cards.
class PortfolioScreen extends ConsumerStatefulWidget {
  const PortfolioScreen({super.key});

  @override
  ConsumerState<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends ConsumerState<PortfolioScreen> {
  int _pill = 1; // "Portföy" selected

  /// Display-only nav labels; navigation is index-driven (`_pill`), so these
  /// are localized at build time without affecting any state comparison.
  static List<String> _financePills(AppLocalizations l10n) => [
        l10n.financePillToday,
        l10n.financePillPortfolio,
        l10n.financePillBudget,
        l10n.financePillGoals,
        l10n.financePillSubscriptions,
        l10n.financePillNews,
      ];

  // 30-day trend, sourced from the design's stylised polyline.
  static const _trend = [
    72, 68, 70, 62, 64, 55, 58, 50, 52, 46, 48, 40, 44, 36, 38, 30,
    33, 28, 32, 25, 28, 22, 26, 20, 24, 18, 22, 16, 20, 14, 18, 12,
  ];

  static const _alloc = [
    (Color(0xFFB88A3E), 0.38, 'USD %38'),
    (Color(0xFF3E5C36), 0.22, 'EUR %22'),
    (Color(0xFF7E6520), 0.18, 'Altın %18'),
    (Color(0xFF8B5A2E), 0.14, 'Kripto %14'),
    (Color(0xFF3E4459), 0.08, 'Hisse %8'),
  ];

  static const _holdings = [
    ('USD', 'Dolar', '5.420 USD · ort. ₺33,80', '₺185.193', '+%4.2', true),
    ('EUR', 'Euro', '2.850 EUR · ort. ₺36,20', '₺107.217', '+%3.9', true),
    ('AU', 'Altın gram', '28 gram · ort. ₺2.840', '₺87.723', '+%10.4', true),
    ('₿', 'Bitcoin', '0.082 BTC · ort. ₺2.140K', '₺68.229', '−%2.1', false),
    ('BIST', 'BIST 30 fonu', '412 adet · ort. ₺92,40', '₺38.988', '+%2.4', true),
  ];

  static const _monthly = [
    ('GELİR', '₺62.400', '3 kaynak · son ay'),
    ('GİDER', '₺38.220', '142 işlem · son ay'),
    ('TASARRUF', '₺24.180', '%38.7 oranı'),
    ('YATIRIM', '₺18.000', 'DCA · ay başı'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.financeTopBarPortfolio,
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          PillNav(
            items: _financePills(l10n),
            selectedIndex: _pill,
            onChanged: (i) {
              setState(() => _pill = i);
              switch (i) {
                case 0:
                  context.go('/finance');
                case 2:
                  context.go('/finance/budget');
                case 3:
                  context.go('/finance/goals');
                case 4:
                  context.go('/finance/subscriptions');
                case 5:
                  context.go('/finance/news');
                default:
                  break;
              }
            },
          ),
          const SizedBox(height: LifeTokens.space5),
          _bigStat(context),
          const SizedBox(height: LifeTokens.space3),
          Sparkline(
            values: _trend.map((e) => e.toDouble()).toList(),
            color: LifeTokens.accent,
            height: 90,
            strokeWidth: 1.5,
          ),
          const SizedBox(height: LifeTokens.space5),
          const AiCard(
            roleTag: 'YORUMCU',
            body:
                '"Çeşitlendirmen iyi. Ancak USD pozisyonun toplam %38 — kur riskinin yüksek tarafında."',
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.financePortfolioSectionAllocation, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _allocationBar(),
          const SizedBox(height: LifeTokens.space3),
          _legend(context),
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.financePortfolioSectionHoldings, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          for (final h in _holdings) _holdingRow(context, h),
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.financePortfolioSectionMonthlySummary, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space3),
          _monthlyGrid(context),
        ],
      ),
    );
  }

  Widget _bigStat(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.financePortfolioNetWorthLabel, style: LifeType.sectionLabel(context)),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('₺487.350', style: LifeType.numLarge(context)),
            const SizedBox(width: 12),
            Text(
              '+₺12.840 · +%2.7',
              style: LifeType.numCaption(context).copyWith(
                fontSize: 13,
                color: LifeTokens.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          l10n.financePortfolioLast30Days,
          style: LifeType.caption(context).copyWith(fontSize: 12),
        ),
      ],
    );
  }

  Widget _allocationBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        height: 6,
        child: Row(
          children: [
            for (var i = 0; i < _alloc.length; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Expanded(
                flex: (_alloc[i].$2 * 100).round(),
                child: Container(color: _alloc[i].$1),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _legend(BuildContext context) {
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final slice in _alloc)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: slice.$1,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              Text(slice.$3,
                  style: LifeType.caption(context).copyWith(fontSize: 12)),
            ],
          ),
      ],
    );
  }

  Widget _holdingRow(BuildContext context,
      (String, String, String, String, String, bool) h) {
    final (ico, name, detail, value, pct, up) = h;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: LifeTokens.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: LifeTokens.bgInset,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              ico,
              style: LifeType.numCaption(context)
                  .copyWith(fontSize: 12, color: LifeTokens.inkSecondary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: LifeType.h2(context)
                        .copyWith(fontSize: 15)),
                const SizedBox(height: 2),
                Text(detail,
                    style: LifeType.caption(context).copyWith(fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value, style: LifeType.numInline(context).copyWith(fontSize: 14)),
              const SizedBox(height: 2),
              Text(
                pct,
                style: LifeType.numCaption(context).copyWith(
                  fontSize: 12,
                  color: up ? LifeTokens.success : LifeTokens.danger,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _monthlyGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.7,
      children: [
        for (final m in _monthly)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: LifeTokens.line),
              borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.$1, style: LifeType.sectionLabel(context)),
                const SizedBox(height: 4),
                Text(m.$2,
                    style: LifeType.h2(context).copyWith(fontSize: 22)),
                const SizedBox(height: 4),
                Text(
                  m.$3,
                  style: LifeType.numCaption(context).copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
