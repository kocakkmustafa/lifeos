// LIFE-UX-05f — golden altyapısı: 6 yüzey × açık/koyu × Camı azalt.
// Yüzeyler saat/tarihten bağımsızdır (sabit "şimdi", sabit veri). flutter_test
// varsayılan Ahem yazı tipi → platformdan bağımsız; %1'e kadar sapma toleranslı.
// Yalnız macOS'ta koşar (diğerlerinde skip; LIFEOS_GOLDEN=1 zorlar).
// Güncelleme: `flutter test --update-goldens test/goldens`.
// Gün Nehri ve Alanlar günün tarih/saat metni taşıdığı için golden dışıdır
// (textScaler testinde kapsanır).
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/nehir/nehir_degisimler.dart';

import 'package:lifeos/l10n/app_localizations.dart';

import '../helpers/degisim_harness.dart';

/// Golden'lar macOS'ta üretildi; Linux CI farklı rasterize eder (piksel farkı).
/// `LIFEOS_GOLDEN=1` zorla koşturur, `LIFEOS_GOLDEN=0` zorla atlar.
String? _atla() {
  final env = Platform.environment['LIFEOS_GOLDEN'];
  final calis = env == '1' ? true : (env == '0' ? false : Platform.isMacOS);
  return calis
      ? null
      : "golden'lar macOS'ta üretildi; Linux CI piksel farkı → yerel regresyon aracı";
}

void main() {
  setUpAll(() {
    final onceki = goldenFileComparator as LocalFileComparator;
    goldenFileComparator = ToleransliKarsilastirici(
      onceki.basedir.resolve('degisimler_golden_test.dart'),
    );
  });

  Future<void> yuzey(
    WidgetTester t,
    String ad, {
    required bool degisimler,
    required DateTime simdi,
    double olcek = 1,
    bool kalin = false,
    required Brightness b,
    required bool cam,
  }) async {
    telefonYuzeyi(t);
    await t.pumpWidget(
      degisimKabugu(
        repo: await doluBeyin(),
        degisimler: degisimler,
        simdi: simdi,
        parlaklik: b,
        camiAzalt: cam,
        metinOlcegi: olcek,
        kalin: kalin,
      ),
    );
    await cozumle(t);
    final etiket =
        '${b == Brightness.dark ? 'koyu' : 'acik'}_${cam ? 'duz' : 'cam'}';
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('files/$ad.$etiket.png'),
    );
  }

  final sahneler =
      <String, Future<void> Function(WidgetTester, Brightness, bool)>{
        'degisim_dolu': (t, b, c) => yuzey(
          t,
          'degisim_dolu',
          degisimler: true,
          simdi: degisimSimdi,
          b: b,
          cam: c,
        ),
        'degisim_bos': (t, b, c) => yuzey(
          t,
          'degisim_bos',
          degisimler: true,
          simdi: degisimBosSimdi,
          b: b,
          cam: c,
        ),
        'degisim_eski': (t, b, c) => yuzey(
          t,
          'degisim_eski',
          degisimler: false,
          simdi: degisimSimdi,
          b: b,
          cam: c,
        ),
        'degisim_kalin': (t, b, c) => yuzey(
          t,
          'degisim_kalin',
          degisimler: true,
          simdi: degisimSimdi,
          kalin: true,
          b: b,
          cam: c,
        ),
        'degisim_yazi2x': (t, b, c) => yuzey(
          t,
          'degisim_yazi2x',
          degisimler: true,
          simdi: degisimSimdi,
          olcek: 2,
          b: b,
          cam: c,
        ),
        'degisim_galeri': (t, b, c) async {
          telefonYuzeyi(t);
          await t.pumpWidget(
            MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: degisimTema(b),
              locale: const Locale('tr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (ctx, ch) => degisimKapsa(ch!, cam: c),
              home: Scaffold(
                body: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    DegisimSatiri(
                      simge: Icons.event_available_outlined,
                      metin: 'Örnek sayım satırı',
                      kaynak: 'Kaynak: ölçüm kayıtları',
                      guven: DegisimGuven.sayim,
                    ),
                    const TutarsizlikSatiri(
                      metin: 'Örnek tutarsızlık satırı',
                      kaynak: 'Kaynak: finans kayıtları',
                    ),
                  ],
                ),
              ),
            ),
          );
          await t.pump();
          final etiket =
              '${b == Brightness.dark ? 'koyu' : 'acik'}_${c ? 'duz' : 'cam'}';
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('files/degisim_galeri.$etiket.png'),
          );
        },
      };

  group(_atla() ?? 'golden', () {
    sahneler.forEach((ad, calistir) {
      for (final b in Brightness.values) {
        for (final cam in [false, true]) {
          testWidgets(
            '$ad ${b.name} ${cam ? 'camı azalt' : 'cam'}',
            (t) => calistir(t, b, cam),
            skip: _atla() != null,
          );
        }
      }
    });
  });
}
