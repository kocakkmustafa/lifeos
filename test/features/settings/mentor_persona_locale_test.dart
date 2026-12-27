import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/mentor_persona_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/settings/mentor_persona_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_persona_copy_');
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 3) % 256)),
    );
  });
  tearDown(() async {
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  Future<void> settleIO(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  for (final language in ['en', 'tr']) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '$language ${brightness.name} persona samples are labelled, localized and selection persists',
        (tester) async {
          tester.view.physicalSize = const Size(900, 1900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          try {
            await tester.pumpWidget(
              ProviderScope(
                child: MaterialApp(
                  locale: Locale(language),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  theme: buildAppTheme(brightness: brightness),
                  home: const MentorPersonaScreen(),
                ),
              ),
            );
            await settleIO(tester);
            expect(
              find.text(language == 'en' ? 'EXAMPLE STYLE' : 'ÖRNEK ÜSLUP'),
              findsNWidgets(3),
            );
            final samples = language == 'en'
                ? [
                    'Choose one small step that feels manageable today.',
                    'You can adjust your plan without abandoning it.',
                    'Choose your next action and decide when you will do it.',
                    'Make the plan specific: what, when and where?',
                    'Focus on what you can influence today.',
                    'Return to the next step within your control.',
                  ]
                : [
                    'Bugün sana uygun gelen küçük bir adım seç.',
                    'Planından vazgeçmeden onu değiştirebilirsin.',
                    'Sıradaki adımını seç ve ne zaman yapacağına karar ver.',
                    'Planı netleştir: ne, ne zaman ve nerede?',
                    'Bugün etkileyebildiğin şeylere odaklan.',
                    'Kontrolündeki bir sonraki adıma dön.',
                  ];
            for (final sample in samples) {
              expect(find.text(sample), findsOneWidget);
            }
            expect(find.textContaining('80 kg'), findsNothing);
            expect(find.textContaining('3 gündür'), findsNothing);
            expect(
              find.text(language == 'en' ? 'Select a style' : 'Bir üslup seç'),
              findsOneWidget,
            );
            final l10n = lookupAppLocalizations(Locale(language));
            for (final choice in [
              (l10n.settingsMentorPersonaCalmName, MentorPersona.calm),
              (l10n.settingsMentorPersonaToughName, MentorPersona.tough),
              (l10n.settingsMentorPersonaStoicName, MentorPersona.stoic),
            ]) {
              await tester.runAsync(() => tester.tap(find.text(choice.$1)));
              await settleIO(tester);
              expect(MentorPersonaService.currentSync(), choice.$2);
              expect(
                HiveService.readSecureSetting('mentor_persona_id'),
                choice.$2.id,
              );
            }
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.runAsync(() async {
              await Hive.close();
              await HiveService.initForTesting(
                fixture.path,
                cipher: HiveAesCipher(
                  List.generate(32, (i) => (i * 7 + 3) % 256),
                ),
              );
              expect(MentorPersonaService.currentSync(), MentorPersona.stoic);
              expect(
                HiveService.readSecureSetting('mentor_persona_id'),
                'stoic',
              );
            });
            expect(tester.takeException(), isNull);
          } finally {
            await tester.pumpWidget(const SizedBox.shrink());
          }
        },
      );
    }
  }
}
