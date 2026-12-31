// L2-173 — the health fields of the profile need the consent; the name and
// the other fields are saved after a no as well. Invented values only.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/settings/user_profile_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/health_value_gate_fake.dart';

void main() {
  late Directory dir;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i));
  const saved = <String, dynamic>{
    'name': 'A',
    'heightCm': 170.0,
    'weightKg': 60.0,
    'bloodType': 'A+',
    'chronicDiseases': ['asthma', 'heart'],
    'allergies': 'pollen',
  };

  Future<void> start() async {
    dir = await Directory.systemTemp.createTemp('lifeos_profile_consent_');
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(dir.path, cipher: cipher);
  }

  Future<void> stop() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  }

  setUp(start);
  tearDown(stop);

  group('the store', () {
    for (final (field, value) in [
      ('heightCm', 171.0),
      ('weightKg', 61.0),
      ('bloodType', 'B+'),
      ('chronicDiseases', ['asthma', 'heart', 'thyroid']),
      ('allergies', 'nuts'),
    ]) {
      test('$field: after a no the rest is saved and it stays', () async {
        await HiveService.writeUserProfile(saved);
        final gate = bindFakeHealthGate();
        final ok = await HiveService.writeUserProfile({
          ...saved,
          'name': 'B',
          field: value,
        });
        expect(ok, isFalse);
        expect(gate.asked, [ScopeService.currentScope()]);
        expect(HiveService.readUserProfile(), {...saved, 'name': 'B'});
        gate.yes = true;
        expect(
          await HiveService.writeUserProfile({...saved, field: value}),
          isTrue,
        );
        expect(HiveService.readUserProfile(), {...saved, field: value});
      });
    }

    test('a first profile without the consent holds no health value', () async {
      bindFakeHealthGate();
      expect(await HiveService.writeUserProfile(saved), isFalse);
      final now = HiveService.readUserProfile()!;
      expect(now['name'], 'A');
      expect([
        now['heightCm'],
        now['weightKg'],
        now['bloodType'],
        now['chronicDiseases'],
        now['allergies'],
      ], everyElement(isNull));
    });

    test('a changed name, an emptied field and one illness less ask '
        'nothing', () async {
      await HiveService.writeUserProfile(saved);
      final gate = bindFakeHealthGate();
      final less = {
        ...saved,
        'name': 'B',
        'heightCm': null,
        'chronicDiseases': ['heart'],
        'allergies': '',
      };
      expect(await HiveService.writeUserProfile(less), isTrue);
      expect(HiveService.readUserProfile(), less);
      expect(gate.asked, isEmpty);
    });

    test('words of the setup are not kept past the question', () async {
      bindFakeHealthGate();
      await expectLater(
        HiveService.saveUserIdentity({'health': <String, dynamic>{}}),
        throwsA(isA<HealthValueNotAllowed>()),
      );
      expect(HiveService.readUserIdentity(), isNull);
    });
  });

  testWidgets('the form: the name is saved after a no and the health field '
      'shows what is saved', (t) async {
    t.view
      ..physicalSize = const Size(800, 3000)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(() => HiveService.writeUserProfile(saved));
    final gate = bindFakeHealthGate();
    await t.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: UserProfileScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
    final l = AppLocalizations.of(t.element(find.byType(UserProfileScreen)))!;
    await t.enterText(find.widgetWithText(TextField, 'A').first, 'B');
    final weight = find.widgetWithText(TextField, '60.0');
    await t.enterText(weight, '75');
    final save = find.text(l.settingsProfileUpdateButton);
    await t.runAsync(() => t.tap(save));
    // The box works outside of the test's clock.
    for (var i = 0; i < 200; i++) {
      if (find.text(l.settingsProfileUpdatedSnack).evaluate().isNotEmpty) break;
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump();
    }
    expect(find.text(l.settingsProfileUpdatedSnack), findsOneWidget);
    expect(gate.asked, hasLength(1));
    expect(HiveService.readUserProfile()!['name'], 'B');
    expect(HiveService.readUserProfile()!['weightKg'], 60.0);
    expect(find.text('75', skipOffstage: false), findsNothing);
  });
}
