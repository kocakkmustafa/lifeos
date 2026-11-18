import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/plan_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/health_front_page.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_saglik.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Bugün > Sağlık > İlaç ve takviye (LIFE-UI-04). Ekran yalnız gösterir:
/// alınan/kalan doz ve program. "Alındı" işaretleme ve plan kurma sohbette.
class MedsFrontScreen extends ConsumerWidget {
  const MedsFrontScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(todayDateProvider);
    final plan = ref.watch(medPlanProvider);
    final entries = ref.watch(healthEntriesProvider(date));

    final takenMap = <String, List<String>>{};
    var totalTaken = 0;
    for (final e in entries) {
      if (e.trackerType == TrackerTypes.medTaken ||
          e.trackerType == TrackerTypes.suppTaken) {
        final itemId = e.meta?['itemId'] as String? ?? '';
        final time = e.meta?['scheduleTime'] as String? ?? '';
        takenMap.putIfAbsent(itemId, () => []).add(time);
        totalTaken++;
      }
    }

    var remaining = 0;
    for (final item in plan.items) {
      final taken = takenMap[item.id] ?? const <String>[];
      for (final t in item.scheduleTimes) {
        if (!taken.contains(t)) remaining++;
      }
    }
    final total = plan.totalScheduledDoses;

    Widget group(String title, List<MedPlanItem> items) => LifeCard(
      title: title,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        children: [
          for (final item in items)
            HealthKvRow(
              title: item.name,
              subtitle: [
                if (item.dosage != null) item.dosage!,
                for (final t in item.scheduleTimes)
                  '$t ${(takenMap[item.id] ?? const <String>[]).contains(t) ? s.medsTaken : s.medsPending}',
              ].join(' · '),
              divider: item != items.last,
            ),
        ],
      ),
    );

    return HealthFrontPage(
      title: l10n.todayMedsTitle,
      chatLabel: s.chatAsk,
      children: [
        if (plan.items.isEmpty)
          LifeCard(child: Text(s.medsEmpty, style: LifeType.body(context)))
        else ...[
          LifeHeroCard(
            label: l10n.todayMedsTitle,
            value: l10n.todayMedsTakenCount(totalTaken, total),
            caption: remaining > 0
                ? l10n.todayMedsRemainingCount(remaining)
                : null,
            progress: total > 0 ? (totalTaken / total).clamp(0.0, 1.0) : 0,
          ),
          if (plan.medications.isNotEmpty)
            group(l10n.todayMedsGroupMeds, plan.medications),
          if (plan.supplements.isNotEmpty)
            group(l10n.todayMedsGroupSupplements, plan.supplements),
        ],
      ],
    );
  }
}
