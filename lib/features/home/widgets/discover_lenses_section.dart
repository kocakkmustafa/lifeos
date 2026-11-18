import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/domain/discover/discover_lens.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// "Keşfet lensleri": five one-tap entries into the existing area screens.
/// No counts, badges, queries or permissions (LIFE-P0-07).
class DiscoverLensesSection extends StatelessWidget {
  const DiscoverLensesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              header: true,
              child: Text(
                l10n.discoverLensesTitle,
                style: LifeType.caption(
                  context,
                ).copyWith(color: LifePalette.of(context).inkSecondary),
              ),
            ),
          ),
          for (final lens in discoverLenses)
            _LensCard(
              key: ValueKey('discover-lens-${lens.id.name}'),
              lens: lens,
              title: titleFor(l10n, lens.id),
              question: questionFor(l10n, lens.id),
            ),
        ],
      ),
    );
  }

  static String titleFor(AppLocalizations l, DiscoverLensId id) => switch (id) {
    DiscoverLensId.life => l.homeDomainLife,
    DiscoverLensId.finance => l.homeDomainFinance,
    DiscoverLensId.health => l.homeDomainHealth,
    DiscoverLensId.educationWork => l.discoverLensEducationWorkTitle,
    DiscoverLensId.assets => l.homeDomainAssets,
  };

  static String questionFor(AppLocalizations l, DiscoverLensId id) =>
      switch (id) {
        DiscoverLensId.life => l.discoverLensLifeQuestion,
        DiscoverLensId.finance => l.discoverLensFinanceQuestion,
        DiscoverLensId.health => l.discoverLensHealthQuestion,
        DiscoverLensId.educationWork => l.discoverLensEducationWorkQuestion,
        DiscoverLensId.assets => l.discoverLensAssetsQuestion,
      };

  static IconData iconFor(DiscoverLensId id) => switch (id) {
    DiscoverLensId.life => Icons.self_improvement_outlined,
    DiscoverLensId.finance => Icons.account_balance_wallet_outlined,
    DiscoverLensId.health => Icons.favorite_border,
    DiscoverLensId.educationWork => Icons.school_outlined,
    DiscoverLensId.assets => Icons.inventory_2_outlined,
  };
}

class _LensCard extends StatelessWidget {
  final DiscoverLens lens;
  final String title;
  final String question;
  const _LensCard({
    super.key,
    required this.lens,
    required this.title,
    required this.question,
  });

  @override
  Widget build(BuildContext context) {
    final palette = LifePalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        label: '$title. $question',
        excludeSemantics: true,
        onTap: () => context.push(lens.route),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: LifeGlass(
            onTap: () => context.push(lens.route),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  DiscoverLensesSection.iconFor(lens.id),
                  size: 22,
                  color: palette.inkSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: LifeType.body(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        question,
                        style: LifeType.caption(
                          context,
                        ).copyWith(color: palette.inkSecondary),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 18, color: palette.inkTertiary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
