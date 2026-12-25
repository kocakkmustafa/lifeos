import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/core/utils/date_keys.dart';
import 'package:lifeos/domain/discover/discover_lens.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';

/// L2-088: the progressive start screen. Off: `/home` is exactly the former
/// start screen (Discover with all five areas) and nothing is stored.
const bool kProgressiveStart = false;

/// Which start screen `/home` shows. Routes, links and names stay the same
/// in both; only what `/home` shows first differs.
enum StartScreenChoice {
  /// The start screen of 1.6.1 and of main: all five areas.
  former,

  /// Little first (the chat, then the areas the person uses), more as they
  /// use the app; all of it after [kStartAllAfterRecordDays] days.
  simple,
}

/// Days with any record after which the simple start shows everything.
const int kStartAllAfterRecordDays = 14;

/// Device setting, no record of the person: switching never changes,
/// hides or deletes data, and either side is one tap away at any time.
abstract final class StartScreenStore {
  static const key = 'start.screen';

  /// Stored choice; nothing stored is the former start screen. So a person
  /// who updates keeps the start screen they know until they choose.
  static StartScreenChoice read(SharedPreferences prefs, {bool on = true}) {
    if (!on) return StartScreenChoice.former;
    return prefs.getString(key) == StartScreenChoice.simple.name
        ? StartScreenChoice.simple
        : StartScreenChoice.former;
  }

  /// Called at the end of the first setup. Only a person who has never
  /// finished it before starts simple, only when nothing is stored yet (an
  /// earlier choice is never overwritten) and only when the phone holds no
  /// record, habit or asset of the person (data brought over by a restore,
  /// a transfer or a sign-in keeps the former start screen). In doubt, and
  /// on any failure of [hasOwnData], the former start screen stays.
  static Future<void> markNewPerson({
    required bool setupFinished,
    required Future<bool> Function() hasOwnData,
    bool on = kProgressiveStart,
    Future<SharedPreferences> Function() prefs = SharedPreferences.getInstance,
  }) async {
    if (!on || setupFinished) return;
    final p = await prefs();
    if (p.containsKey(key)) return;
    final bool owns;
    try {
      owns = await hasOwnData();
    } catch (_) {
      return;
    }
    if (owns) return;
    await p.setString(key, StartScreenChoice.simple.name);
  }
}

/// Whether the phone already holds records of the person, as the end of the
/// first setup asks it. [setupLoggedWater]: the setup itself logged today's
/// water, so a health record of today alone does not count.
typedef StartOwnDataCheck =
    Future<bool> Function({required bool setupLoggedWater});

final startOwnDataCheckProvider = Provider<StartOwnDataCheck>(
  (ref) => ({required bool setupLoggedWater}) async {
    final days = StreakService.recordDayKeysByModule();
    final today = dateKeyFromDate(DateTime.now());
    for (final entry in days.entries) {
      final own = setupLoggedWater && entry.key == 'health'
          ? entry.value.difference({today})
          : entry.value;
      if (own.isNotEmpty) return true;
    }
    if ((await ref.read(habitRepositoryProvider).getHabits()).isNotEmpty) {
      return true;
    }
    return (await ref.read(assetsRepositoryProvider).getAssets()).isNotEmpty;
  },
);

/// What the end of the first setup calls (OnboardingV2Screen._complete).
typedef StartNewPersonMark =
    Future<void> Function({
      required bool setupFinished,
      required bool setupLoggedWater,
    });

final startNewPersonMarkProvider = Provider<StartNewPersonMark>(
  (ref) =>
      ({required bool setupFinished, required bool setupLoggedWater}) =>
          StartScreenStore.markNewPerson(
            setupFinished: setupFinished,
            hasOwnData: () => ref.read(startOwnDataCheckProvider)(
              setupLoggedWater: setupLoggedWater,
            ),
          ),
);

class StartScreenChoiceNotifier extends AsyncNotifier<StartScreenChoice> {
  @override
  Future<StartScreenChoice> build() async {
    if (!kProgressiveStart) return StartScreenChoice.former;
    return StartScreenStore.read(await SharedPreferences.getInstance());
  }

  Future<void> choose(StartScreenChoice choice) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(StartScreenStore.key, choice.name)) {
      throw StateError('Start screen choice was not saved');
    }
    state = AsyncData(choice);
  }
}

final startScreenChoiceProvider =
    AsyncNotifierProvider<StartScreenChoiceNotifier, StartScreenChoice>(
      StartScreenChoiceNotifier.new,
      retry: (_, _) => null,
    );

/// What the person has used so far, as the simple start screen needs it.
class StartUsage {
  const StartUsage({required this.recordDays, required this.areasInUse});

  /// Distinct days with any record (health, education, finance, journal).
  final int recordDays;

  /// Areas with at least one record of their own.
  final Set<DiscoverLensId> areasInUse;

  /// Everything is shown once the person has used the app long enough.
  bool get showsAll => recordDays >= kStartAllAfterRecordDays;

  /// Areas the simple start shows, in the order of the former start screen.
  List<DiscoverLens> get visibleLenses => [
    for (final lens in discoverLenses)
      if (showsAll || areasInUse.contains(lens.id)) lens,
  ];

  static StartUsage of({
    required Map<String, Set<String>> dayKeysByModule,
    required int habits,
    required int assets,
  }) {
    Set<String> days(String m) => dayKeysByModule[m] ?? const {};
    return StartUsage(
      recordDays: {for (final s in dayKeysByModule.values) ...s}.length,
      areasInUse: {
        if (days('health').isNotEmpty) DiscoverLensId.health,
        if (days('finance').isNotEmpty) DiscoverLensId.finance,
        if (days('education').isNotEmpty) DiscoverLensId.educationWork,
        if (habits > 0 || days('journal').isNotEmpty) DiscoverLensId.life,
        if (assets > 0) DiscoverLensId.assets,
      },
    );
  }
}

/// Read when `/home` is built and again each time the person comes back to
/// it (HomeScreen invalidates it); the record days come from the same
/// readers as the general streak.
final startRecordDaysProvider = Provider.autoDispose<Map<String, Set<String>>>(
  (ref) => StreakService.recordDayKeysByModule(),
);
