// LIFE-UI-04 — Yaşam ayrıntı ekranları (şükran, meditasyon, nefes, yaşam
// tarzı, karakter, vizyon, proje, özgürlük, şablon kütüphanesi): giriş formu
// yok, "Sohbette ..." satırı var, en küçük yazı 12.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/domain/lifestyle_activity.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart';
import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/features/life/screens/breathing_screen.dart';
import 'package:lifeos/features/life/screens/character_detail_screen.dart';
import 'package:lifeos/features/life/screens/freedom_simulator_screen.dart';
import 'package:lifeos/features/life/screens/gratitude_journal_screen.dart';
import 'package:lifeos/features/life/screens/lifestyle_activities_screen.dart';
import 'package:lifeos/features/life/screens/meditation_programs_screen.dart';
import 'package:lifeos/features/life/screens/project_detail_screen.dart';
import 'package:lifeos/features/life/screens/vision_detail_screen.dart';
import 'package:lifeos/features/templates/universal_template_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ui04_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const chatLink = ValueKey('life-chat-link');

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  Future<List<String>> pump(
    WidgetTester t,
    Widget screen, {
    String language = 'tr',
    Brightness brightness = Brightness.light,
  }) => pumpUi04(
    t,
    screen,
    repo: MemoryEntries(),
    language: language,
    brightness: brightness,
  );

  // Tekrarlayan animasyonlu ya da sağlayıcı geçersiz kılan ekranlar için.
  Future<void> pumpPlain(
    WidgetTester t,
    Widget screen, {
    String language = 'tr',
    List<Override> overrides = const [],
    bool settle = true,
  }) async {
    t.view.physicalSize = const Size(390, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAppTheme(),
          home: screen,
        ),
      ),
    );
    if (settle) {
      await t.pumpAndSettle();
    } else {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  for (final language in ['tr', 'en']) {
    final chatAdd = language == 'tr' ? 'Sohbette ekle' : 'Add in chat';
    for (final brightness in Brightness.values) {
      final tag = '$language ${brightness.name}';

      testWidgets('$tag şükran: form yok, sohbet satırı, kendi sözleri', (
        t,
      ) async {
        final day = DateTime.now().toIso8601String().substring(0, 10);
        FlutterSecureStorage.setMockInitialValues({
          'gratitude_${day}_l2': 'kendi sözlerim',
        });
        final pushed = await pump(
          t,
          const GratitudeJournalScreen(),
          language: language,
          brightness: brightness,
        );
        expect(find.byType(TextField), findsNothing);
        expect(find.byType(FilledButton), findsNothing);
        expect(find.text('kendi sözlerim'), findsOneWidget);
        expect(find.text(chatAdd), findsOneWidget);
        expectMinFont(t);
        await t.ensureVisible(find.byKey(chatLink));
        expect(
          t.getSize(find.byKey(chatLink)).height,
          greaterThanOrEqualTo(48),
        );
        await t.tap(find.byKey(chatLink));
        await t.pumpAndSettle();
        expect(pushed, ['/chat']);
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('$language meditasyon: program satırları, form yok', (t) async {
      await pump(t, const MeditationProgramsScreen(), language: language);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byType(InkWell), findsWidgets);
      expectMinFont(t);
      await t.tap(find.byType(InkWell).at(1));
      await t.pumpAndSettle();
      expectMinFont(t);
      expect(t.takeException(), isNull);
    });

    testWidgets('$language nefes: sayaç düğmesi kalır, yazı >= 12', (t) async {
      await pumpPlain(
        t,
        const BreathingScreen(),
        language: language,
        settle: false,
      );
      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expectMinFont(t);
      await t.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('$language yaşam tarzı: ekleme/silme yok, sohbet satırı', (
      t,
    ) async {
      await pumpPlain(
        t,
        const LifestyleActivitiesScreen(),
        language: language,
        overrides: [
          lifestyleActivitiesProvider.overrideWith(
            (ref) => <LifestyleActivity>[],
          ),
        ],
      );
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byIcon(Icons.delete_outline), findsNothing);
      expect(find.byKey(chatLink), findsOneWidget);
      expectMinFont(t);
      expect(t.takeException(), isNull);
    });

    testWidgets('$language vizyon: alan kartları ve sohbet satırı', (t) async {
      final vision = LifeVision(
        id: 'v',
        timeframe: VisionTimeframe.year5,
        pillarDescriptions: {LifeArea.health: 'Düzenli uyuyan biri.'},
      );
      await pump(t, VisionDetailScreen(vision: vision), language: language);
      expect(find.text('Düzenli uyuyan biri.'), findsOneWidget);
      expect(find.byKey(chatLink), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expectMinFont(t);
    });

    testWidgets('$language proje: ilerleme ve sohbet satırı', (t) async {
      final project = LifeProject(
        id: 'p',
        title: 'Mobil uygulama',
        category: ProjectCategory.career,
        progress: 0.4,
        milestones: const ['Fikir ve kapsam'],
      );
      await pump(t, ProjectDetailScreen(project: project), language: language);
      expect(find.text('Fikir ve kapsam'), findsOneWidget);
      expect(find.byKey(chatLink), findsOneWidget);
      expectMinFont(t);
    });

    testWidgets('$language karakter ve özgürlük: dürüst boş durum', (t) async {
      await pump(
        t,
        CharacterDetailScreen(
          trait: CharacterTrait(id: 'c', name: 'n', description: 'd'),
        ),
        language: language,
      );
      expectMinFont(t);
      await pump(
        t,
        FreedomSimulatorScreen(
          freedomScore: LifeMetric(label: 'x', value: 0),
          currentRunway: 0,
        ),
        language: language,
      );
      expect(find.byType(Slider), findsNothing);
      expectMinFont(t);
    });

    testWidgets('$language şablon kütüphanesi: arama kalır, sohbet satırı', (
      t,
    ) async {
      await pump(t, const UniversalTemplateScreen(), language: language);
      expect(find.byType(TextField), findsOneWidget);
      await t.scrollUntilVisible(
        find.byKey(chatLink),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(chatLink), findsOneWidget);
      expect(find.text(chatAdd), findsOneWidget);
      expectMinFont(t);
      expect(t.takeException(), isNull);
    });
  }

  test('LifestyleActivity enum kapsamı korunur', () {
    expect(ActivityStatus.values.length, 4);
    expect(lifestyleActivitiesProvider, isNotNull);
  });
}
