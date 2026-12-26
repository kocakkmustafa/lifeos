import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/search/records/record_search_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';

/// L2-094: views that are ready before a word is typed. Each one only sets
/// the filters the person could set by hand (area, memory, days), so it finds
/// what the search finds: the active owner's records of the areas that are
/// on now, read from the records themselves. No view keeps a list of its own,
/// so a deleted record is in none of them.
enum ReadyView {
  week(days: SearchDatePreset.last7),
  money(
    needs: SearchSensitive.finance,
    area: SearchSensitive.finance,
    days: SearchDatePreset.last30,
  ),
  health(
    needs: SearchSensitive.health,
    area: SearchSensitive.health,
    days: SearchDatePreset.last7,
  ),

  /// The memory's free words may be of any area: they are found only while
  /// every area is on.
  memory(needs: SearchSensitive.all, memoryOnly: true);

  const ReadyView({
    this.needs = 0,
    this.area = 0,
    this.memoryOnly = false,
    this.days = SearchDatePreset.all,
  });

  /// The [SearchSensitive] bits that must be on for the view to find
  /// anything; 0 = none.
  final int needs;

  /// The area the view filters by; 0 = none.
  final int area;
  final bool memoryOnly;
  final SearchDatePreset days;

  /// The views of the areas in [on]. A view that could only be empty,
  /// because an area is off, is not offered at all.
  static List<ReadyView> forAreas(int on) => [
    for (final v in values)
      if (on & v.needs == v.needs) v,
  ];
}

/// True while nothing is asked: no word, no filter, no days.
final searchAsksNothingProvider = Provider.autoDispose<bool>((ref) {
  final chosen = ref.watch(recordFiltersProvider);
  return ref.watch(searchQueryProvider).trim().isEmpty &&
      ref.watch(searchFiltersProvider).preset == SearchDatePreset.all &&
      chosen.areas == 0 &&
      !chosen.memoryOnly &&
      chosen.entity == null;
});

class ReadyViewChips extends ConsumerWidget {
  const ReadyViewChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // Not before the areas are known: the views would move under the finger.
    final on = ref.watch(searchAreasOnProvider).asData?.value;
    if (on == null) return const SizedBox.shrink();
    return LifeCard(
      key: const ValueKey('ready-views'),
      title: l10n.searchReadyTitle,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final view in ReadyView.forAreas(on))
            LifeChip(
              key: ValueKey('ready-view-${view.name}'),
              label: switch (view) {
                ReadyView.week => l10n.searchReadyWeek,
                ReadyView.money => l10n.searchReadyMoney,
                ReadyView.health => l10n.searchReadyHealth,
                ReadyView.memory => l10n.settingsRowMemoryTitle,
              },
              selected: false,
              onTap: () {
                ref
                    .read(recordFiltersProvider.notifier)
                    .choose(
                      RecordFilters(
                        areas: view.area,
                        memoryOnly: view.memoryOnly,
                      ),
                    );
                ref.read(searchFiltersProvider.notifier).setPreset(view.days);
              },
            ),
        ],
      ),
    );
  }
}
