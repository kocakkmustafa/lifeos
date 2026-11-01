import 'dart:async';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';

void main() {
  test(
    'real Hive reopen restores appearance and preserves unrelated metadata',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'lifeos_appearance_',
      );
      addTearDown(() async {
        await Hive.close();
        await directory.delete(recursive: true);
      });
      await HiveService.initForTesting(directory.path);
      await HiveService.writeAppMeta({
        'hydrationGoalMl': 2400,
        'deviceId': 'test-device',
      });
      final first = AppearanceController();
      expect(first.hydrateFromStorage(), isTrue);
      expect(
        await first.update(
          reduceGlass: true,
          reduceMotion: true,
          themeMode: ThemeMode.dark,
        ),
        isTrue,
      );
      first.dispose();
      await HiveService.initForTesting(directory.path);
      final reopened = AppearanceController();
      expect(reopened.hydrateFromStorage(), isTrue);
      addTearDown(reopened.dispose);
      expect(reopened.state.reduceGlass, isTrue);
      expect(reopened.state.reduceMotion, isTrue);
      expect(reopened.state.themeMode, ThemeMode.dark);
      expect(HiveService.readAppMeta()?['hydrationGoalMl'], 2400);
      expect(HiveService.readAppMeta()?['deviceId'], 'test-device');
    },
  );
  test(
    'appearance is published only after a successful durable write',
    () async {
      final done = Completer<void>();
      final controller = AppearanceController(
        initial: const AppearancePreferences(),
        persist: (_) => done.future,
      );
      addTearDown(controller.dispose);
      final saving = controller.update(reduceGlass: true);
      expect(controller.state.reduceGlass, isFalse);
      done.complete();
      expect(await saving, isTrue);
      expect(controller.state.reduceGlass, isTrue);
    },
  );
  test('a failed appearance write preserves both preferences', () async {
    final controller = AppearanceController(
      initial: const AppearancePreferences(reduceMotion: true),
      persist: (_) async => throw StateError('disk unavailable'),
    );
    addTearDown(controller.dispose);
    expect(await controller.update(reduceGlass: true), isFalse);
    expect(controller.state.reduceGlass, isFalse);
    expect(controller.state.reduceMotion, isTrue);
  });
  test('a reconstructed controller restores the stored choices', () async {
    var saved = const AppearancePreferences();
    final first = AppearanceController(
      initial: saved,
      persist: (value) async => saved = value,
    );
    expect(await first.update(reduceGlass: true, reduceMotion: true), isTrue);
    first.dispose();
    final second = AppearanceController(initial: saved, persist: (_) async {});
    addTearDown(second.dispose);
    expect(second.state.reduceGlass, isTrue);
    expect(second.state.reduceMotion, isTrue);
  });
}
