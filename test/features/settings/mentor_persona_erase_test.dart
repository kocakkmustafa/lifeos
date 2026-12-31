import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/mentor_persona_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/settings/mentor_persona_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

void main() {
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('persona-erase-');
    await HiveService.initForTesting(
      directory.path,
      cipher: HiveAesCipher(List.generate(32, (i) => i)),
    );
  });
  tearDown(() async {
    BackupLifecycle.debugResetForTesting();
    await Hive.close();
    await directory.delete(recursive: true);
  });

  for (final language in ['en', 'tr']) {
    testWidgets('$language: a manner tapped while an erase runs is answered', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(900, 1900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final l10n = lookupAppLocalizations(Locale(language));
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildAppTheme(brightness: Brightness.light),
            home: const MentorPersonaScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // A wipe waits for the one before it: its future must be of this zone.
      BackupLifecycle.debugResetForTesting();
      final erase = Completer<void>();
      final erased = BackupLifecycle.wipe(() => erase.future);
      await tester.tap(find.text(l10n.settingsMentorPersonaToughName));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(l10n.commonNotSavedSnack), findsOneWidget);
      expect(MentorPersonaService.currentSync(), MentorPersona.calm);

      erase.complete();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await erased;
      // Nothing is written once the erase is over.
      expect(HiveService.readSecureSetting('mentor_persona_id'), isNull);
    });
  }
}
