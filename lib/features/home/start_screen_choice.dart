import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/domain/discover/discover_lens.dart';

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

  /// Called when the first setup is shown. Only a person who has never
  /// finished it (a new install) starts simple, and only when nothing is
  /// stored yet; an earlier choice is never overwritten.
  static Future<void> markNewPerson({
    required bool setupFinished,
    bool on = kProgressiveStart,
    Future<SharedPreferences> Function() prefs = SharedPreferences.getInstance,
  }) async {
    if (!on || setupFinished) return;
    final p = await prefs();
    if (p.containsKey(key)) return;
    await p.setString(key, StartScreenChoice.simple.name);
  }
}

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

/// Read when `/home` is built; the record days come from the same readers
/// as the general streak.
final startRecordDaysProvider = Provider.autoDispose<Map<String, Set<String>>>(
  (ref) => StreakService.recordDayKeysByModule(),
);
