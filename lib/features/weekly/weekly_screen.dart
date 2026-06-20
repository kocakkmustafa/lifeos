import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/weekly` — Refleksiyon / Z-Raporu.
///
/// Weekly essence summary (Mood / Odak / Alışkanlık / Hizalama), AI
/// reflection, retreat questions and a 30-day theme cloud. Until enough
/// real tracked data accumulates, each section shows an honest empty
/// state rather than fabricated figures.
class WeeklyScreen extends ConsumerWidget {
  const WeeklyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.miscWeeklyTopBarLabel,
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'insights'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(l10n.miscWeeklyTitle,
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 10),
          Text(l10n.miscWeeklySectionEssence,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space3),
          EmptyState(
            icon: Icons.insights_outlined,
            message: l10n.weeklyEssenceEmpty,
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.miscWeeklySectionRetreat,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          EmptyState(
            icon: Icons.self_improvement_outlined,
            message: l10n.weeklyReflectionEmpty,
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.miscWeeklySectionThemes,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space3),
          EmptyState(
            icon: Icons.cloud_outlined,
            message: l10n.weeklyThemesEmpty,
          ),
        ],
      ),
    );
  }
}
