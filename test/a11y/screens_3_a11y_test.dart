// LIFE-019 (üçüncü küme): Yaşam ayrıntı ekranları (şükran günlüğü, meditasyon
// programları, vizyon, proje, karakter, özgürlük) açık/koyu temada
// erişilebilirlik kılavuzları ve 2x metin ölçeğinde taşma yok. Ağ yok; sahte
// güvenli depolama, sohbet yolu için iki duraklı yönlendirici. Karşıtlıkta
// deponun kararlı denetimi (stableTextContrastGuideline) kullanılır.
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:lifeos/shared/design/life_kit.dart';

import '../support/stable_text_contrast_guideline.dart';

Widget _uygulama(
  Widget home, {
  required bool koyu,
  required double olcek,
  Locale dil = const Locale('tr'),
}) {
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
      locale: dil,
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
      Locale dil,
    });

/// Şükran deposunun okuması hata verir (FlutterSecureStorage sahte haritası).
class _BozukHarita extends MapBase<String, String> {
  @override
  String? operator [](Object? key) =>
      throw PlatformException(code: 'a11y-okuma-hatasi');
  @override
  void operator []=(String key, String value) =>
      throw PlatformException(code: 'a11y-yazma-hatasi');
  @override
  void clear() {}
  @override
  Iterable<String> get keys => const [];
  @override
  String? remove(Object? key) => null;
}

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

/// [kanit]: asıl içeriğin çizildiğini iddia eder. [hazirla] pompadan önce
/// (ör. bozuk depo), [sonra] ekran çizildikten sonra (ör. alt sayfayı aç)
/// koşar; [kanit] en sonda.
_Pompa _ekran(
  Widget Function() ekran,
  void Function(AppLocalizations l) kanit, {
  void Function()? hazirla,
  Future<void> Function(WidgetTester t)? sonra,
}) => (t, {required koyu, required olcek, dil = const Locale('tr')}) async {
  hazirla?.call();
  t.view.physicalSize = _yuzeyBoyutu(olcek);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(_uygulama(ekran(), koyu: koyu, olcek: olcek, dil: dil));
  await _bekle(t);
  expect(find.byType(IconButton), findsWidgets, reason: 'geri düğmesi');
  if (sonra != null) {
    await sonra(t);
    await _bekle(t);
  }
  // İçerik kanıtı her dilde koşar: metinler o koşunun yerelleştirmesinden
  // ya da dilden bağımsız sahte veriden gelir.
  kanit(lookupAppLocalizations(dil));
  expect(Localizations.localeOf(t.element(find.byType(Scaffold).last)), dil);
};

/// Meditasyon listesinin ilk programına dokunur; alt sayfa açılır.
Future<void> _ilkProgramiAc(WidgetTester t) async {
  await t.tap(find.byType(LifeRow).hitTestable().first);
}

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
    (_) => expect(find.text('kendi sözlerim'), findsOneWidget),
  ),
  'Meditasyon programları': _ekran(() => const MeditationProgramsScreen(), (l) {
    // İlk ve son program satırı çizilmiş olmalı.
    expect(find.textContaining(l.meditationProg1Title), findsWidgets);
    expect(find.textContaining(l.meditationProg6Title), findsWidgets);
  }),
  'Meditasyon alt sayfası': _ekran(() => const MeditationProgramsScreen(), (l) {
    // Alt sayfa açık: ilk programın ilk oturumu ve taslak notu çizildi.
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.textContaining(l.meditationProg1S1), findsOneWidget);
    expect(find.text(l.lifeMeditationOutlineNote), findsOneWidget);
  }, sonra: _ilkProgramiAc),
  'Şükran hata durumu': _ekran(() => const GratitudeJournalScreen(), (l) {
    expect(find.text(l.genericError), findsOneWidget);
    expect(find.text(l.retry), findsOneWidget);
    expect(find.text('kendi sözlerim'), findsNothing);
  }, hazirla: () => FlutterSecureStorage.setMockInitialValues(_BozukHarita())),
  'Vizyon ayrıntısı': _ekran(
    () => VisionDetailScreen(vision: _vizyon),
    (_) => expect(find.text('Düzenli uyuyan biri.'), findsOneWidget),
  ),
  'Proje ayrıntısı': _ekran(
    () => ProjectDetailScreen(project: _proje),
    (_) => expect(find.text('Fikir ve kapsam'), findsOneWidget),
  ),
  'Karakter ayrıntısı': _ekran(
    () => CharacterDetailScreen(
      trait: CharacterTrait(id: 'a11y-c', name: 'Sabır', description: 'd'),
    ),
    // Gövde kartı (üst çubuk başlığı değil) çizilmiş olmalı.
    (l) => expect(find.text(l.lifeCharacterEmptyMessage), findsOneWidget),
  ),
  'Özgürlük simülatörü': _ekran(
    () => FreedomSimulatorScreen(
      freedomScore: LifeMetric(label: 'x', value: 0),
      currentRunway: 0,
    ),
    // Gövde kartı ve alt not (üst çubuk başlığı değil) çizilmiş olmalı.
    (l) {
      expect(find.text(l.lifeFreedomEmptyMessage), findsOneWidget);
      expect(find.text(l.lifeFreedomDisclaimer), findsOneWidget);
    },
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

  // Taşma düzeltmesi olağan düzeni değiştirmez: 1x'te "Tekrar Dene" hata
  // metniyle aynı satırda, sağda; de 2x'te kart içinde kalır.
  for (final (dil, olcek) in const [(Locale('tr'), 1.0), (Locale('de'), 2.0)]) {
    testWidgets('Şükran hata kartı düzeni (${dil.languageCode} ${olcek}x)', (
      t,
    ) async {
      try {
        await _ekranlar['Şükran hata durumu']!(
          t,
          koyu: false,
          olcek: olcek,
          dil: dil,
        );
        final l = lookupAppLocalizations(dil);
        final metin = t.getRect(find.text(l.genericError));
        final dugme = t.getRect(find.widgetWithText(TextButton, l.retry));
        final kart = t.getRect(find.byType(LifeCard).first);
        expect(dugme.left, greaterThanOrEqualTo(metin.right));
        expect(dugme.center.dy, closeTo(metin.center.dy, metin.height));
        expect(dugme.right, lessThanOrEqualTo(kart.right));
        expect(dugme.height, greaterThanOrEqualTo(48));
        expect(t.takeException(), isNull);
      } finally {
        await _bosalt(t);
      }
    });
  }

  for (final e in _ekranlar.entries) {
    for (final koyu in [false, true]) {
      group('${e.key} (${koyu ? 'koyu' : 'açık'})', () {
        final kilavuzlar = <String, AccessibilityGuideline Function()>{
          'Android dokunma hedefi': () => androidTapTargetGuideline,
          'iOS dokunma hedefi': () => iOSTapTargetGuideline,
          'etiketli dokunma hedefi': () => labeledTapTargetGuideline,
          'metin karşıtlığı': () => stableTextContrastGuideline,
          // Birleşmiş satırlar (LifeRow: başlık + alt satır tek düğüm)
          // yukarıdaki denetimde ölçülmez; bu denetim her görünür Text'i ölçer.
          'metin karşıtlığı (birleşmiş satırlar dahil)': () =>
              allVisibleTextContrastGuideline,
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
        // Uzun yerel (de) metinler de 2x'te taşmamalı.
        for (final dil in const [Locale('tr'), Locale('de')]) {
          testWidgets('2x metin ölçeği (${dil.languageCode}): taşma yok', (
            t,
          ) async {
            try {
              await e.value(t, koyu: koyu, olcek: 2, dil: dil);
              expect(t.takeException(), isNull);
            } finally {
              await _bosalt(t);
            }
          });
        }
      });
    }
  }
}
