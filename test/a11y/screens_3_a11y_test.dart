// LIFE-019 (üçüncü küme): Yaşam ayrıntı ekranları (şükran günlüğü, meditasyon
// programları, vizyon, proje, karakter, özgürlük) açık/koyu temada
// erişilebilirlik kılavuzları ve 2x metin ölçeğinde taşma yok. Ağ yok; sahte
// güvenli depolama, sohbet yolu için iki duraklı yönlendirici. Karşıtlıkta
// deponun kararlı denetimi (stableTextContrastGuideline) kullanılır.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/features/life/screens/character_detail_screen.dart';
import 'package:lifeos/features/life/screens/freedom_simulator_screen.dart';
import 'package:lifeos/features/life/screens/gratitude_journal_screen.dart';
import 'package:lifeos/features/life/screens/meditation_programs_screen.dart';
import 'package:lifeos/features/life/screens/project_detail_screen.dart';
import 'package:lifeos/features/life/screens/vision_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../support/stable_text_contrast_guideline.dart';

Widget _uygulama(Widget home, {required bool koyu, required double olcek}) {
  // Ekran ikinci rotadadır: `showBack` geri düğmesi (canPop) çizilir ve
  // kılavuzlara girer.
  final router = GoRouter(
    initialLocation: '/ekran',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('kok')),
        routes: [GoRoute(path: 'ekran', builder: (_, _) => home)],
      ),
      GoRoute(
        path: '/chat',
        builder: (_, _) => const Scaffold(body: Text('chat-page')),
      ),
    ],
  );
  addTearDown(router.dispose);
  return ProviderScope(
    child: MaterialApp.router(
      routerConfig: router,
      theme: buildAppTheme(
        brightness: koyu ? Brightness.dark : Brightness.light,
      ),
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(olcek),
          disableAnimations: true,
        ),
        child: child!,
      ),
    ),
  );
}

typedef _Pompa =
    Future<void> Function(
      WidgetTester t, {
      required bool koyu,
      required double olcek,
    });

Future<void> _bekle(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// Bekleyen zamanlayıcıları boşaltır.
Future<void> _bosalt(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 500));
  }
}

/// Ekranlar tembel ListView; tüm içerik çizilsin diye uzun yüzey kullanılır.
Size _yuzeyBoyutu(double olcek) => Size(390, olcek > 1 ? 9000 : 3500);

/// [kanit]: asıl içeriğin çizildiğini iddia eder.
_Pompa _ekran(Widget Function() ekran, void Function() kanit) =>
    (t, {required koyu, required olcek}) async {
      t.view.physicalSize = _yuzeyBoyutu(olcek);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(_uygulama(ekran(), koyu: koyu, olcek: olcek));
      await _bekle(t);
      expect(find.byType(IconButton), findsWidgets, reason: 'geri düğmesi');
      kanit();
    };

final _vizyon = LifeVision(
  id: 'a11y-v',
  timeframe: VisionTimeframe.year5,
  pillarDescriptions: {LifeArea.health: 'Düzenli uyuyan biri.'},
);

final _proje = LifeProject(
  id: 'a11y-p',
  title: 'Mobil uygulama',
  category: ProjectCategory.career,
  progress: 0.4,
  milestones: const ['Fikir ve kapsam'],
);

final _ekranlar = <String, _Pompa>{
  'Şükran günlüğü': _ekran(
    () => const GratitudeJournalScreen(),
    () => expect(find.text('kendi sözlerim'), findsOneWidget),
  ),
  'Meditasyon programları': _ekran(() => const MeditationProgramsScreen(), () {
    // İlk ve son program satırı çizilmiş olmalı.
    expect(find.textContaining('7 Günlük Mindfulness'), findsWidgets);
    expect(find.textContaining('Vipassana (Insight)'), findsWidgets);
  }),
  'Vizyon ayrıntısı': _ekran(
    () => VisionDetailScreen(vision: _vizyon),
    () => expect(find.text('Düzenli uyuyan biri.'), findsOneWidget),
  ),
  'Proje ayrıntısı': _ekran(
    () => ProjectDetailScreen(project: _proje),
    () => expect(find.text('Fikir ve kapsam'), findsOneWidget),
  ),
  'Karakter ayrıntısı': _ekran(
    () => CharacterDetailScreen(
      trait: CharacterTrait(id: 'a11y-c', name: 'Sabır', description: 'd'),
    ),
    () => expect(find.text('Karakter'), findsWidgets),
  ),
  'Özgürlük simülatörü': _ekran(
    () => FreedomSimulatorScreen(
      freedomScore: LifeMetric(label: 'x', value: 0),
      currentRunway: 0,
    ),
    () => expect(find.text('Özgürlük hesabı'), findsWidgets),
  ),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final gun = DateTime.now().toIso8601String().substring(0, 10);
    FlutterSecureStorage.setMockInitialValues({
      'gratitude_${gun}_l2': 'kendi sözlerim',
    });
  });

  for (final e in _ekranlar.entries) {
    for (final koyu in [false, true]) {
      group('${e.key} (${koyu ? 'koyu' : 'açık'})', () {
        final kilavuzlar = <String, AccessibilityGuideline Function()>{
          'Android dokunma hedefi': () => androidTapTargetGuideline,
          'iOS dokunma hedefi': () => iOSTapTargetGuideline,
          'etiketli dokunma hedefi': () => labeledTapTargetGuideline,
          'metin karşıtlığı': () => stableTextContrastGuideline,
        };
        for (final k in kilavuzlar.entries) {
          testWidgets(k.key, (t) async {
            final h = t.ensureSemantics();
            try {
              await e.value(t, koyu: koyu, olcek: 1);
              await expectLater(t, meetsGuideline(k.value()));
            } finally {
              await _bosalt(t);
              h.dispose();
            }
          });
        }
        testWidgets('2x metin ölçeği: taşma yok', (t) async {
          try {
            await e.value(t, koyu: koyu, olcek: 2);
            expect(t.takeException(), isNull);
          } finally {
            await _bosalt(t);
          }
        });
      });
    }
  }
}
