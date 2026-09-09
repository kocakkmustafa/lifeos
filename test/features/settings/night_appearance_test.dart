import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';

void main() {
  test(
    'root construction does not read unopened storage; hydrates once',
    () async {
      var reads = 0, writes = 0;
      final controller = AppearanceController(
        read: () {
          reads++;
          return const AppearancePreferences(themeMode: ThemeMode.dark);
        },
        persist: (_) async {
          writes++;
        },
      );
      addTearDown(controller.dispose);
      expect(reads, 0);
      expect(controller.state.isLoaded, isFalse);
      expect(controller.state.themeMode, ThemeMode.system);
      expect(await controller.update(themeMode: ThemeMode.light), isFalse);
      expect(writes, 0);
      expect(controller.hydrateFromStorage(), isTrue);
      expect(controller.state.themeMode, ThemeMode.dark);
      expect(controller.hydrateFromStorage(), isTrue);
      expect(reads, 1);
    },
  );
  test(
    'failed hydration is retryable without publishing false loaded state',
    () {
      var attempts = 0;
      final controller = AppearanceController(
        read: () {
          if (attempts++ == 0) throw StateError('storage unavailable');
          return const AppearancePreferences(themeMode: ThemeMode.light);
        },
      );
      addTearDown(controller.dispose);
      expect(controller.hydrateFromStorage(), isFalse);
      expect(controller.state.isLoaded, isFalse);
      expect(controller.hydrateFromStorage(), isTrue);
      expect(controller.state.themeMode, ThemeMode.light);
    },
  );
  test('invalid or missing stored choice resolves to System', () {
    for (final value in [null, 'sepia', 9, true, 'Dark']) {
      expect(
        AppearancePreferences.fromMeta({'appearanceTheme': value}).themeMode,
        ThemeMode.system,
      );
    }
    expect(AppearancePreferences.fromMeta(null).themeMode, ThemeMode.system);
    expect(
      AppearancePreferences.fromMeta(const {
        'appearanceTheme': 'dark',
      }).themeMode,
      ThemeMode.dark,
    );
    expect(
      AppearancePreferences.fromMeta(const {
        'appearanceTheme': 'light',
      }).themeMode,
      ThemeMode.light,
    );
  });
  test(
    'theme write is durable before publication and excludes concurrent writes',
    () async {
      final done = Completer<void>();
      final controller = AppearanceController(
        initial: const AppearancePreferences(reduceGlass: true),
        persist: (_) => done.future,
      );
      addTearDown(controller.dispose);
      final save = controller.update(themeMode: ThemeMode.dark);
      expect(controller.state.themeMode, ThemeMode.system);
      expect(await controller.update(themeMode: ThemeMode.light), isFalse);
      done.complete();
      expect(await save, isTrue);
      expect(controller.state.themeMode, ThemeMode.dark);
      expect(controller.state.reduceGlass, isTrue);
    },
  );
  test('failed theme save preserves all appearance values', () async {
    final controller = AppearanceController(
      initial: const AppearancePreferences(
        themeMode: ThemeMode.dark,
        reduceMotion: true,
      ),
      persist: (_) async => throw StateError('disk unavailable'),
    );
    addTearDown(controller.dispose);
    expect(
      await controller.update(themeMode: ThemeMode.light, reduceGlass: true),
      isFalse,
    );
    expect(controller.state.themeMode, ThemeMode.dark);
    expect(controller.state.reduceGlass, isFalse);
    expect(controller.state.reduceMotion, isTrue);
  });
}
