// LIFE-130 / D5 — Bugün rutin kartı altyazısı: seri metni tercihe bağlı;
// tercih okuma hatası Bugün view-model'ini düşürmez.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/application/today/today_builder_service_v2.dart';
import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/domain/today/entities/today_view_model.dart';

class _ThrowingPrefs extends StreakPreferencesNotifier {
  @override
  Future<StreakPreferences> build() async => throw StateError('prefs down');
}

class _EnabledPrefs extends StreakPreferencesNotifier {
  @override
  Future<StreakPreferences> build() async =>
      const StreakPreferences(enabled: true);
}

class _FakeBuilder implements TodayBuilderServiceV2 {
  final shown = <bool>[];

  @override
  Future<TodayViewModel> buildViewModel(
    DateTime date, {
    bool showStreak = false,
    bool Function(DateTime day)? isPaused,
  }) async {
    shown.add(showStreak);
    return const TodayViewModel(
      cards: [],
      overallProgress: 0,
      dayCompleted: false,
      dateKey: '2026-12-14',
      requiredCount: 0,
      completedCount: 0,
      routineCards: [],
      hasAnyHealth: false,
      hasEducation: false,
      hasFinance: false,
      hasLife: false,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected call: ${invocation.memberName}');
}

String? _sub({
  bool showStreak = false,
  int streak = 4,
  bool done = false,
  bool missed = false,
}) => TodayBuilderServiceV2.routineSubtitle(
  showStreak: showStreak,
  streak: streak,
  done: done,
  missed: missed,
);

void main() {
  group('routineSubtitle', () {
    test('showStreak true → "day streak" var', () {
      expect(_sub(showStreak: true), '🔥 4 day streak');
    });

    test('showStreak false → seri yok, altyazı null', () {
      expect(_sub(), isNull);
    });

    test('false + done → ayraçsız, null yok', () {
      expect(_sub(done: true), '✅ Done today');
    });

    test('false + missed → ayraçsız, null yok', () {
      expect(_sub(missed: true), '⚠️ Missed yesterday');
    });

    test('false + done + missed → tek ayraç, "null" yok', () {
      final s = _sub(done: true, missed: true)!;
      expect(s, '⚠️ Missed yesterday · ✅ Done today');
      expect(s, isNot(contains('null')));
      expect(s, isNot(contains('streak')));
    });

    test('true + done + missed → hepsi', () {
      expect(
        _sub(showStreak: true, done: true, missed: true),
        '⚠️ Missed yesterday · ✅ Done today · 🔥 4 day streak',
      );
    });
  });

  group('todayViewModelProvider', () {
    test(
      'tercih okuma hatası → view-model kurulur, showStreak false',
      () async {
        final b = _FakeBuilder();
        final c = ProviderContainer(
          overrides: [
            todayBuilderServiceProvider.overrideWithValue(b),
            streakPreferencesProvider.overrideWith(_ThrowingPrefs.new),
          ],
        );
        addTearDown(c.dispose);
        // Tercih hata durumuna otursun (Bugün onu izler).
        await c
            .read(streakPreferencesProvider.future)
            .then((_) {}, onError: (_) {});
        expect(c.read(streakPreferencesProvider).hasError, isTrue);
        await c.read(todayViewModelProvider.future);
        expect(b.shown.last, isFalse);
      },
    );

    test('tercih açık → showStreak true', () async {
      final b = _FakeBuilder();
      final c = ProviderContainer(
        overrides: [
          todayBuilderServiceProvider.overrideWithValue(b),
          streakPreferencesProvider.overrideWith(_EnabledPrefs.new),
        ],
      );
      addTearDown(c.dispose);
      await c.read(streakPreferencesProvider.future);
      await c.read(todayViewModelProvider.future);
      expect(b.shown.last, isTrue);
    });
  });
}
