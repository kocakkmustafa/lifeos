// Corrective candidate: actual stored helper + real temporary Hive metadata.
// UNRUN. No SDK was invoked; no native/provider/semantic acceptance is claimed.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/localization/stored_locale.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const cases = <({String name, List<Locale> preferred, Locale expected})>[
    (
      name: 'unsupported first then French',
      preferred: [Locale('ru'), Locale('fr')],
      expected: Locale('fr'),
    ),
    (
      name: 'unsupported first then Portuguese region',
      preferred: [Locale('ru'), Locale('pt', 'PT')],
      expected: Locale('pt', 'BR'),
    ),
    (
      name: 'all unsupported',
      preferred: [Locale('ru'), Locale('uk')],
      expected: Locale('en'),
    ),
    (
      name: 'plain device Chinese uses Simplified script',
      preferred: [Locale('zh'), Locale('fr')],
      expected: Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    ),
    (
      name: 'Traditional Chinese falls through to Hindi',
      preferred: [Locale('zh', 'TW'), Locale('hi')],
      expected: Locale('hi'),
    ),
  ];

  test('the UI resolver uses the full ordered locale list', () {
    for (final value in cases) {
      expect(
        AppLocale.resolve(value.preferred, AppLocale.supported),
        value.expected,
        reason: value.name,
      );
    }
    expect(
      AppLocale.resolve(const [], AppLocale.supported),
      const Locale('en'),
    );
  });

  group('stored helper and actual temporary Hive metadata', () {
    late Directory directory;
    late String? previousUser;
    final cipher = HiveAesCipher(List<int>.generate(32, (index) => index));

    setUp(() async {
      directory = await Directory.systemTemp.createTemp(
        'lifeos_stored_locale_',
      );
      previousUser = ScopeService.currentUserId();
      ScopeService.setCurrentUserId(null);
      await Hive.close();
      HiveService.debugResetInitializedForTesting();
    });

    tearDown(() async {
      await Hive.close();
      HiveService.debugResetInitializedForTesting();
      ScopeService.setCurrentUserId(previousUser);
      if (await directory.exists()) await directory.delete(recursive: true);
    });

    for (final value in cases) {
      test(
        'system selection: ${value.name} matches the UI resolver without metadata writes',
        () async {
          await HiveService.initForTesting(directory.path, cipher: cipher);
          const metadata = <String, dynamic>{
            'uiLocaleTag': null,
            'schemaVersion': 9,
          };
          await HiveService.writeAppMeta(metadata);
          expect(storedOrDeviceLocale(value.preferred), value.expected);
          expect(
            storedOrDeviceLocale(value.preferred),
            AppLocale.resolve(value.preferred, AppLocale.supported),
          );
          expect(HiveService.readAppMeta(), metadata);
        },
      );
    }

    test(
      'an explicit Arabic override precedes every device preference',
      () async {
        await HiveService.initForTesting(directory.path, cipher: cipher);
        const metadata = <String, dynamic>{
          'uiLocaleTag': 'ar',
          'schemaVersion': 9,
        };
        await HiveService.writeAppMeta(metadata);
        for (final value in cases) {
          expect(storedOrDeviceLocale(value.preferred), const Locale('ar'));
        }
        expect(storedOrDeviceLocale(const []), const Locale('ar'));
        expect(HiveService.readAppMeta(), metadata);
      },
    );

    test(
      'an explicit Simplified stored tag retains script before device preferences',
      () async {
        await HiveService.initForTesting(directory.path, cipher: cipher);
        const metadata = <String, dynamic>{
          'uiLocaleTag': 'ZH_hAnS',
          'schemaVersion': 9,
        };
        await HiveService.writeAppMeta(metadata);
        const hans = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
        for (final value in cases) {
          expect(storedOrDeviceLocale(value.preferred), hans);
        }
        expect(storedOrDeviceLocale(const []), hans);
        expect(HiveService.readAppMeta(), metadata);
      },
    );

    test(
      'an unsupported stored tag falls through to the full device list',
      () async {
        await HiveService.initForTesting(directory.path, cipher: cipher);
        const metadata = <String, dynamic>{
          'uiLocaleTag': 'zh',
          'schemaVersion': 9,
        };
        await HiveService.writeAppMeta(metadata);
        expect(
          storedOrDeviceLocale(const [Locale('ru'), Locale('fr')]),
          const Locale('fr'),
        );
        expect(HiveService.readAppMeta(), metadata);
      },
    );

    test(
      'preboot context-free reads never initialize storage or persist system choice',
      () async {
        expect(HiveService.isInitialized, isFalse);
        for (final value in cases) {
          expect(storedOrDeviceLocale(value.preferred), value.expected);
        }
        expect(storedOrDeviceLocale(const []), const Locale('en'));
        expect(HiveService.isInitialized, isFalse);
        expect(HiveService.readAppMeta(), isNull);
        expect(
          await directory.list().toList(),
          isEmpty,
          reason: 'The helper must not open Hive boxes on its own.',
        );
      },
    );
  });
}
