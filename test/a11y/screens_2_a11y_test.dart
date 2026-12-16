// LIFE-019 (ikinci küme): tanılama, gizlilik ve veri, hukuki belgeler
// (gizlilik + koşullar), arşiv merkezi ve dışa aktarma ekranları açık/koyu
// temada erişilebilirlik kılavuzları ve 2x metin ölçeğinde taşma yok.
// Ağ yok; geçici şifreli Hive, sahte sağlayıcılar. Karşıtlıkta deponun kararlı
// denetimi (stableTextContrastGuideline) kullanılır.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/archive_center/archive_center_screen.dart';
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
  for (var i = 0; i < 6; i++) {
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
Size _yuzeyBoyutu(double olcek) => Size(390, olcek > 1 ? 14000 : 5500);

/// [kanit]: asıl içeriğin (yükleme/hata değil) çizildiğini iddia eder.
_Pompa _ekran(
  Widget Function() ekran,
  List<dynamic> Function() gecersiz,
  void Function() kanit,
) => (t, {required koyu, required olcek}) async {
  t.view.physicalSize = _yuzeyBoyutu(olcek);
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
  'Gizlilik politikası': _ekran(
    () => const LegalScreen(docType: LegalDocType.privacy),
    () => [],
    () => expect(find.byType(LegalScreen), findsOneWidget),
  ),
  'Kullanım koşulları': _ekran(
    () => const LegalScreen(docType: LegalDocType.terms),
    () => [],
    () => expect(find.byType(LegalScreen), findsOneWidget),
  ),
  'Arşiv merkezi': _ekran(
    () => const ArchiveCenterScreen(),
    () => [],
    () => expect(find.byType(ArchiveCenterScreen), findsOneWidget),
  ),
  'Dışa aktar': _ekran(
    () => const ExportScreen(),
    () => [],
    () => expect(find.byType(ExportScreen), findsOneWidget),
  ),
};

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
