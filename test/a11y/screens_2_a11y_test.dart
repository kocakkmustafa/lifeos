// LIFE-019 (ikinci küme): tanılama, gizlilik ve veri, hukuki belgeler
// (gizlilik + koşullar), arşiv merkezi ve dışa aktarma ekranları açık/koyu
// temada erişilebilirlik kılavuzları ve 2x metin ölçeğinde taşma yok.
// Ağ yok; geçici şifreli Hive, sahte sağlayıcılar. Karşıtlıkta deponun kararlı
// denetimi (stableTextContrastGuideline) kullanılır.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/archive_center/archive_center_screen.dart';
import 'package:lifeos/features/archive_center/presentation/archive_center_provider.dart';
import 'package:lifeos/features/diagnostics/diagnostics_screen.dart';
import 'package:lifeos/features/export/export_screen.dart';
import 'package:lifeos/features/legal/legal_screen.dart';
import 'package:lifeos/features/privacy/privacy_data_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../support/stable_text_contrast_guideline.dart';

Widget _uygulama(
  Widget home,
  List<dynamic> overrides, {
  required bool koyu,
  required double olcek,
}) => ProviderScope(
  overrides: [...overrides],
  child: MaterialApp(
    theme: buildAppTheme(brightness: koyu ? Brightness.dark : Brightness.light),
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(olcek)),
      child: child!,
    ),
    home: home,
  ),
);

typedef _Pompa =
    Future<void> Function(
      WidgetTester t, {
      required bool koyu,
      required double olcek,
    });

Future<void> _bekle(WidgetTester t) async {
  // Giriş animasyonu (LifeEnter) 600 ms; pay bırakılır.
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
/// Uzun belgeler (hukuki metin) için [kat] ile büyütülür.
Size _yuzeyBoyutu(double olcek, double kat) =>
    Size(390, (olcek > 1 ? 14000 : 5500) * kat);

/// [kanit]: asıl içeriğin (yükleme/hata değil) ekranın sonuna kadar
/// çizildiğini iddia eder.
_Pompa _ekran(
  Widget Function() ekran,
  List<dynamic> Function() gecersiz,
  void Function() kanit, {
  double kat = 1,
}) => (t, {required koyu, required olcek}) async {
  t.view.physicalSize = _yuzeyBoyutu(olcek, kat);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(_uygulama(ekran(), gecersiz(), koyu: koyu, olcek: olcek));
  await _bekle(t);
  kanit();
};

final _tr = lookupAppLocalizations(const Locale('tr'));

final _ekranlar = <String, _Pompa>{
  'Tanılama': _ekran(
    () => const DiagnosticsScreen(),
    () => [],
    () => expect(find.text(_tr.diagnosticsIntro), findsOneWidget),
  ),
  'Gizlilik ve veri': _ekran(
    () => const PrivacyDataScreen(),
    () => [],
    () => expect(find.text(_tr.privacyConsentCardTitle), findsOneWidget),
  ),
  // Kanıt: belgenin en sonundaki iletişim notu (ekran sonuna kadar çizildi).
  'Gizlilik politikası': _ekran(
    () => const LegalScreen(docType: LegalDocType.privacy),
    () => [],
    () => expect(find.text(_tr.legalPrivacyContact), findsOneWidget),
    kat: 4,
  ),
  'Kullanım koşulları': _ekran(
    () => const LegalScreen(docType: LegalDocType.terms),
    () => [],
    () => expect(find.text(_tr.legalTermsContact), findsOneWidget),
    kat: 4,
  ),
  // Boş durum değil: arşivde bir ölçüm var, satırı kılavuzlardan geçer.
  'Arşiv merkezi': _ekran(
    () => const ArchiveCenterScreen(),
    () => [
      filteredArchivedCategoriesProvider.overrideWithValue([_arsivdeki]),
    ],
    () => expect(find.text(_arsivdeki.title), findsOneWidget),
  ),
  'Dışa aktar': _ekran(() => const ExportScreen(), () => [], () {
    expect(find.text(_tr.exportIncludeArchived), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget);
  }),
};

const _arsivdeki = Tracker(
  id: 'a11y-arsiv-1',
  title: 'Arşivdeki ölçüm',
  icon: 'category',
  colorHex: '#5B8DEF',
  sortOrder: 0,
  isArchived: true,
  valueType: TrackerValueType.numeric,
  unit: 'count',
  createdAtEpochMs: 0,
  updatedAtEpochMs: 0,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dizin;
  final sifre = HiveAesCipher(List<int>.generate(32, (i) => i + 1));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dizin = await Directory.systemTemp.createTemp('a11y_screens2_');
    EncryptedBoxOpener.debugCipherProvider = () async => sifre;
    await HiveService.initForTesting('${dizin.path}/hive', cipher: sifre);
    ScopeService.setCurrentUserId('a11y-screens2-user');
  });
  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    try {
      await dizin.delete(recursive: true);
    } catch (_) {}
  });

  // Dışa aktar "Arşivlenenleri dahil et": satır ve anahtar tek düğüm; etiket
  // bir kez okunur, açık/kapalı durumu ve dokunma eylemi aynı düğümde.
  testWidgets('Dışa aktar: arşiv anahtarı etiketli tek açma/kapama düğümü', (
    t,
  ) async {
    final h = t.ensureSemantics();
    try {
      await _ekranlar['Dışa aktar']!(t, koyu: false, olcek: 1);
      final dugum = t.getSemantics(find.byType(Switch));
      final veri = dugum.getSemanticsData();
      expect(veri.label, _tr.exportIncludeArchived);
      expect(veri.flagsCollection.isToggled, isNot(ui.Tristate.none));
      expect(veri.hasAction(ui.SemanticsAction.tap), isTrue);
    } finally {
      await _bosalt(t);
      h.dispose();
    }
  });

  // Tek düğüme birleştirme davranışı değiştirmez: anahtara ve satıra dokunmak
  // aynı filtreyi açıp kapatır.
  testWidgets('Dışa aktar: anahtar ve satır arşiv filtresini değiştirir', (
    t,
  ) async {
    try {
      await _ekranlar['Dışa aktar']!(t, koyu: false, olcek: 1);
      bool deger() => t.widget<Switch>(find.byType(Switch)).value;
      final ilk = deger();
      await t.tap(find.byType(Switch));
      await t.pump();
      expect(deger(), !ilk);
      await t.tap(find.text(_tr.exportIncludeArchived));
      await t.pump();
      expect(deger(), ilk);
    } finally {
      await _bosalt(t);
    }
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
