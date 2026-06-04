import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/budget` — Claude Design V2.
///
/// 1:1 port of `Finance Details.html` → screen-budget. Month header with
/// big mono total + over/remaining progress, AI line, 8 category track
/// bars (over-limit rows tint red), and the auto-debit recurring list.
class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  int _pill = 2;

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

  static const _categories = [
    ('Kira & faturalar', 14800, 15000, 'sabit · otomatik'),
    ('Yemek · dışarıda', 6420, 5000, '34 işlem'),
    ('Market', 5840, 7000, '11 işlem'),
    ('Ulaşım', 2180, 3000, 'yakıt + toplu'),
    ('Sağlık', 3450, 4000, 'spor + supplement'),
    ('Eğlence', 1680, 2500, 'abonelik + sinema'),
    ('Eğitim', 2290, 3000, 'kitap + kurs'),
    ('Diğer', 1560, 3500, 'tampon'),
  ];

  static const _recurring = [
    ('Kira', "her ayın 1'i · otomatik talimat", '−₺12.500', 'aylık'),
    ('Spotify · Netflix · iCloud', '3 abonelik · ay ortası', '−₺680', 'aylık'),
    ('Spor salonu', "her ayın 5'i", '−₺1.200', 'aylık'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.financeTopBarBudget,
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
                case 1:
                  context.go('/finance/portfolio');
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
          _header(context),
          const SizedBox(height: LifeTokens.space5),
          AiCard(
            roleTag: l10n.financeRoleTagPlanner,
            body:
                '"Yemek-dışarıda kategorisi 4 gün önce sınırı aştı. Marketten ev yemeği planlasak ay sonunu rahat geçeriz."',
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.financeBudgetSectionCategories, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          for (final cat in _categories) ...[
            _categoryBlock(context, cat),
            const SizedBox(height: LifeTokens.space4),
          ],
          const SizedBox(height: LifeTokens.space2),
          Text(l10n.financeBudgetSectionFixedExpenses,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          for (final r in _recurring) _recurringRow(context, r),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.of(context)!.financeBudgetMonthHeader,
            style: LifeType.sectionLabel(context)),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('₺38.220', style: LifeType.numLarge(context)),
            const SizedBox(width: 8),
            Text(
              '/ ₺45.000 bütçe',
              style: LifeType.numCaption(context).copyWith(fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox(
            height: 5,
            child: Stack(
              children: [
                Container(color: LifeTokens.bgInset),
                FractionallySizedBox(
                  widthFactor: 0.849,
                  child: Container(color: LifeTokens.inkPrimary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('%84.9 tüketildi',
                style: LifeType.numCaption(context).copyWith(fontSize: 11)),
            Text('kalan ₺6.780 · 4 gün',
                style: LifeType.numCaption(context).copyWith(fontSize: 11)),
          ],
        ),
      ],
    );
  }

  Widget _categoryBlock(
    BuildContext context,
    (String, int, int, String) cat,
  ) {
    final spent = cat.$2;
    final limit = cat.$3;
    final ratio = (spent / limit).clamp(0.0, 1.2);
    final over = spent > limit;
    final warn = ratio > 0.85 && !over;
    final fillColor = over
        ? LifeTokens.danger
        : (warn ? LifeTokens.warning : LifeTokens.inkPrimary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(cat.$1,
                  style: LifeType.body(context).copyWith(fontSize: 14)),
            ),
            Text('₺${_fmt(spent)}',
                style: LifeType.numInline(context).copyWith(fontSize: 13)),
            Text(' / ₺${_fmt(limit)}',
                style: LifeType.numCaption(context).copyWith(fontSize: 12)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 4,
            child: Stack(
              children: [
                Container(color: LifeTokens.bgInset),
                FractionallySizedBox(
                  widthFactor: ratio.clamp(0.0, 1.0).toDouble(),
                  child: Container(color: fillColor),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              over
                  ? AppLocalizations.of(context)!
                      .financeBudgetOverLimit((ratio * 100).round())
                  : '%${(ratio * 100).round()}',
              style: LifeType.numCaption(context).copyWith(
                fontSize: 11,
                color: over ? LifeTokens.danger : LifeTokens.inkTertiary,
              ),
            ),
            Text(cat.$4,
                style: LifeType.numCaption(context).copyWith(fontSize: 11)),
          ],
        ),
      ],
    );
  }

  Widget _recurringRow(
    BuildContext context,
    (String, String, String, String) r,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: LifeTokens.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.$1, style: LifeType.body(context).copyWith(fontSize: 14)),
                const SizedBox(height: 2),
                Text(r.$2,
                    style: LifeType.caption(context).copyWith(fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(r.$3, style: LifeType.numInline(context).copyWith(fontSize: 14)),
              const SizedBox(height: 2),
              Text(r.$4,
                  style: LifeType.numCaption(context).copyWith(fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  static String _fmt(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
