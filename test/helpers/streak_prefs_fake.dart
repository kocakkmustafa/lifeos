import 'package:flutter_riverpod/misc.dart';

import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/core/services/streak_service.dart';

/// D5 (LIFE-130) test yardımcısı: seri tercihini sabit bir değerle kurar.
class FakeStreakPreferencesNotifier extends StreakPreferencesNotifier {
  FakeStreakPreferencesNotifier(this._value);
  final StreakPreferences _value;

  @override
  Future<StreakPreferences> build() async => _value;
}

/// Seri tercihi [enabled] ile kurulmuş provider override'ı.
Override streakPrefsOverride({
  required bool enabled,
  String? pausedSince,
  List<StreakPauseRange> pausedRanges = const [],
}) => streakPreferencesProvider.overrideWith(
  () => FakeStreakPreferencesNotifier(
    StreakPreferences(
      enabled: enabled,
      pausedSince: pausedSince,
      pausedRanges: pausedRanges,
    ),
  ),
);
