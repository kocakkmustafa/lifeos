/// Device desk 19, point C: what the strip writes (or undoes) is shown at once
/// by the area screens. The strip writes through the gate, outside Riverpod;
/// the chat is pushed over the area screen, so the lists that screen read
/// stay alive and would show the old rows until a restart.
library;

import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/story_writes.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart'
    show moodHistoryProvider, moodTodayProvider;
import 'package:lifeos/features/education/education_invalidate.dart';
import 'package:lifeos/features/finance/finance_invalidate.dart';
import 'package:lifeos/features/finance/providers/finance_a_providers.dart'
    as fin_a;
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';

/// The lists of every area a story kind writes to, besides the finance and
/// education lists of their own helpers. A list that already follows its
/// store (health day entries, journal, trackers) is not here.
List<ProviderOrFamily> get storyAreaProviders => [
  // Finance: goals, subscriptions, portfolio.
  goalsProvider,
  subscriptionsProvider,
  dueSubscriptionsProvider,
  assetsProvider,
  fin_a.assetDetailProvider,
  // Things and their reminders.
  assetsListProvider,
  assetDueItemsProvider,
  assetDetailProvider,
  // Routines and their check-ins.
  activeRoutinesProvider,
  routineListItemsProvider,
  // Body measures and vitals.
  bodyMeasurementsProvider,
  bodyCompositionSnapshotProvider,
  latestVitalsProvider,
  // The day's mood: Today's card and the mood screen.
  moodTodayProvider,
  moodHistoryProvider,
];

/// After a strip save or undo: every area list is read again, and
/// [appRefreshProvider] is bumped for the lists that follow it.
void refreshStoryAreas(
  void Function(ProviderOrFamily) invalidate,
  void Function() bumpAppRefresh,
) {
  invalidateFinanceProviders(invalidate);
  invalidateEducationProviders(invalidate);
  for (final p in storyAreaProviders) {
    invalidate(p);
  }
  bumpAppRefresh();
  storyWrites.value++;
}
