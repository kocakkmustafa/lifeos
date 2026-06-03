import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/goals` — Claude Design V2.
///
/// 1:1 port of `Finance Details.html` → screen-goals. Big mono headline %
/// · italic AI line · 5 active goals (name + %, progress, current/target,
/// ETA line) · completed goals strip.
class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  int _pill = 3;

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

  static const _goals = [
    (
      'Acil fon · 6 ay gider',
      0.72,
      '₺162.000',
      '/ ₺225.000',
      'tahmini bitiş · 14 Eyl 2026 · ayda ₺7.500'
    ),
    (
      'Yaz tatili · Yunanistan',
      0.88,
      '₺44.000',
      '/ ₺50.000',
      'tahmini bitiş · 25 May 2026 · ayda ₺3.000'
    ),
    (
      'Ev peşinatı · 3 oda 1 salon',
      0.34,
      '₺680.000',
      '/ ₺2.000.000',
      'tahmini bitiş · Mar 2030 · ayda ₺28.000'
    ),
    (
      'Yeni MacBook',
      0.52,
      '₺36.400',
      '/ ₺70.000',
      'tahmini bitiş · Ağu 2026 · ayda ₺5.600'
    ),
    (
      'DCA portföyü · aylık alım',
      0.75,
      '9 ay yapıldı',
      '/ 12 ay yıllık',
      'otomatik · ay başı ₺18.000'
    ),
  ];

  static const _completed = [
    ('Araç satın alma fonu', 'Honda Civic · Ocak 2025', '₺580.000', '14 ay sürdü'),
    ('Kredi kartı kapatma', 'Kasım 2024', '₺48.000', '8 ay sürdü'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.financeTopBarGoals,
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
                case 2:
                  context.go('/finance/budget');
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
            roleTag: l10n.financeRoleTagGuide,
            body:
                '"Acil fon hedefin son 60 günde %18 büyüdü. Bu hızda Eylül\'de tamamlanır — yatırım hedefini öne çekebiliriz."',
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.financeGoalsSectionActive, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          for (final g in _goals) ...[
            _goalBlock(context, g),
            const SizedBox(height: LifeTokens.space5),
          ],
          Text(l10n.financeGoalsSectionCompleted, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          for (final c in _completed) _completedRow(context, c),
          const SizedBox(height: LifeTokens.space5),
          Wrap(
            spacing: 8,
            children: [
              ChipAtom(
                  label: l10n.financeGoalsNewGoalChip,
                  accent: true,
                  leading: Icons.add,
                  onTap: () {}),
              ChipAtom(label: l10n.financeGoalsArchiveChip, onTap: () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.financeGoalsHeaderLabel,
            style: LifeType.sectionLabel(context)),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('%64', style: LifeType.numLarge(context)),
            const SizedBox(width: 10),
            Text(
              '5 aktif hedef · ortalama',
              style: LifeType.numCaption(context).copyWith(fontSize: 13),
            ),
          ],
        ),
      ],
    );
  }

  Widget _goalBlock(
    BuildContext context,
    (String, double, String, String, String) g,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(g.$1,
                  style: LifeType.h2(context).copyWith(fontSize: 15)),
            ),
            Text('%${(g.$2 * 100).round()}',
                style: LifeType.numInline(context).copyWith(fontSize: 14)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 4,
            child: Stack(
              children: [
                Container(color: LifeTokens.bgInset),
                FractionallySizedBox(
                  widthFactor: g.$2.clamp(0.0, 1.0).toDouble(),
                  child: Container(color: LifeTokens.accent),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(g.$3,
                style: LifeType.numInline(context).copyWith(fontSize: 13)),
            const SizedBox(width: 6),
            Text(g.$4,
                style: LifeType.numCaption(context).copyWith(fontSize: 12)),
          ],
        ),
        const SizedBox(height: 4),
        Text(g.$5,
            style: LifeType.caption(context).copyWith(
              fontSize: 12,
              color: LifeTokens.inkTertiary,
            )),
      ],
    );
  }

  Widget _completedRow(BuildContext context,
      (String, String, String, String) c) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: LifeTokens.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: LifeTokens.success,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.check, size: 16, color: LifeTokens.bgPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.$1,
                    style: LifeType.body(context).copyWith(fontSize: 14)),
                const SizedBox(height: 2),
                Text(c.$2,
                    style: LifeType.caption(context).copyWith(fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(c.$3,
                  style: LifeType.numInline(context).copyWith(fontSize: 14)),
              const SizedBox(height: 2),
              Text(c.$4,
                  style: LifeType.numCaption(context).copyWith(fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}
