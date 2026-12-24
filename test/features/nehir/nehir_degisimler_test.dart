// LIFE-UX-05f — Değişimler (W9): zaman bandı, kaynak+güven çipi zorunluluğu,
// tutarsızlık satırı bileşeni, bayrak kapalı = eski akış.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/nehir/nehir_degisimler.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/degisim_harness.dart';

Widget _sar(Widget w) => MaterialApp(
  locale: const Locale('tr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: w)),
);

List<String> _metinler(WidgetTester t) => [
  for (final w in t.widgetList<Text>(find.byType(Text)))
    if (w.data != null) w.data!,
];

void main() {
  group('saf sayım', () {
    final harita = {
      'sleep': {'2026-05-01': 6.0, '2026-05-06': 7.0, '2026-04-10': 5.0},
      'mood': {'2026-05-06': 7.0, '2026-05-07': 8.0},
    };
    test('hafta = son 7 gün, ay = ayın 1\'inden bugüne', () {
      final s = DateTime(2026, 5, 7, 12);
      expect(degisimKayitGunSayisi(harita, DegisimAraligi.hafta, s), 3);
      expect(degisimKayitGunSayisi(harita, DegisimAraligi.ay, s), 3);
      final s2 = DateTime(2026, 5, 20);
      expect(degisimKayitGunSayisi(harita, DegisimAraligi.hafta, s2), 0);
      expect(degisimKayitGunSayisi(harita, DegisimAraligi.ay, s2), 3);
    });
    test('bozuk anahtar ve gelecek gün sayılmaz', () {
      final s = DateTime(2026, 5, 7);
      expect(
        degisimKayitGunSayisi(
          {
            'x': {'bozuk': 1, '2026-05-09': 1, '2026-05-07': 1},
          },
          DegisimAraligi.ay,
          s,
        ),
        1,
      );
    });
  });

  group('bileşenler', () {
    testWidgets('kaynaksız satır kurulamaz (assert) ve çizilmez', (t) async {
      expect(
        () => DegisimSatiri(
          simge: Icons.info,
          metin: 'x',
          kaynak: '  ',
          guven: DegisimGuven.sayim,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('satır: kaynak çipi + güven çipi her zaman var', (t) async {
      for (final g in DegisimGuven.values) {
        await t.pumpWidget(
          _sar(
            DegisimSatiri(
              simge: Icons.info,
              metin: 'Örnek',
              kaynak: 'Kaynak: deneme',
              guven: g,
            ),
          ),
        );
        expect(find.byKey(const ValueKey('degisim-kaynak')), findsOneWidget);
        expect(find.byKey(const ValueKey('degisim-guven')), findsOneWidget);
        expect(find.text('Kaynak: deneme'), findsOneWidget);
      }
    });

    testWidgets(
      'tutarsızlık satırı: etiket + kaynak + güven; renk tek ipucu değil',
      (t) async {
        final h = t.ensureSemantics();
        await t.pumpWidget(
          _sar(
            const TutarsizlikSatiri(
              metin: 'Aynı fatura 2 kez',
              kaynak: 'Kaynak: finans kayıtları',
            ),
          ),
        );
        expect(find.text('Tutarsızlık'), findsOneWidget);
        expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
        expect(find.byKey(const ValueKey('degisim-guven')), findsOneWidget);
        expect(
          find.bySemanticsLabel(
            RegExp('Tutarsızlık.*Aynı fatura 2 kez.*Kaynak'),
          ),
          findsOneWidget,
        );
        h.dispose();
      },
    );

    testWidgets('bant: seçenekler ≥48dp, selected semantiği, seçim değişir', (
      t,
    ) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(
        _sar(NehirDegisimlerBlogu(byKindDay: const {}, simdi: degisimSimdi)),
      );
      for (final a in DegisimAraligi.values) {
        expect(
          t.getSize(find.byKey(ValueKey('degisim-aralik-${a.name}'))).height,
          greaterThanOrEqualTo(48),
        );
      }
      bool secili(String anahtar) => find
          .ancestor(
            of: find.byKey(ValueKey(anahtar)),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Semantics &&
                  w.properties.selected == true &&
                  w.properties.button == true,
            ),
          )
          .evaluate()
          .isNotEmpty;
      expect(secili('degisim-aralik-hafta'), isTrue);
      expect(secili('degisim-aralik-ay'), isFalse);
      await t.tap(find.byKey(const ValueKey('degisim-aralik-ay')));
      await t.pump();
      expect(secili('degisim-aralik-ay'), isTrue);
      expect(secili('degisim-aralik-hafta'), isFalse);
      h.dispose();
    });

    testWidgets(
      'ekran okuyucu: SemanticsAction.tap aralığı gerçekten değiştirir',
      (t) async {
        final h = t.ensureSemantics();
        await t.pumpWidget(
          _sar(NehirDegisimlerBlogu(byKindDay: const {}, simdi: degisimSimdi)),
        );
        t.semantics.tap(find.semantics.byLabel('Bu ay'));
        await t.pump();
        expect(
          find
              .ancestor(
                of: find.byKey(const ValueKey('degisim-aralik-ay')),
                matching: find.byWidgetPredicate(
                  (w) => w is Semantics && w.properties.selected == true,
                ),
              )
              .evaluate()
              .isNotEmpty,
          isTrue,
        );
        h.dispose();
      },
    );

    test(
      'hafta başlangıcı takvim aritmetiği (saat değişimi günlerinde de)',
      () {
        for (final s in [
          DateTime(2026, 3, 30, 1),
          DateTime(2026, 11, 2, 23, 30),
        ]) {
          final b = degisimBaslangic(DegisimAraligi.hafta, s);
          expect(b, DateTime(s.year, s.month, s.day - 6));
          expect(b.hour, 0);
        }
      },
    );

    testWidgets('boş: dürüst boş durum, satır yok; fark-yok notu var', (
      t,
    ) async {
      await t.pumpWidget(
        _sar(NehirDegisimlerBlogu(byKindDay: const {}, simdi: degisimSimdi)),
      );
      expect(find.byKey(const ValueKey('degisim-bos')), findsOneWidget);
      expect(find.byKey(const ValueKey('degisim-kayit-gunu')), findsNothing);
      expect(find.byKey(const ValueKey('degisim-fark-yok')), findsOneWidget);
    });

    testWidgets('dolu: kayıt günü satırı kaynak+güven taşır; aralık değişir', (
      t,
    ) async {
      final harita = {
        'sleep': {'2026-05-06': 7.0, '2026-04-20': 5.0},
      };
      await t.pumpWidget(
        _sar(NehirDegisimlerBlogu(byKindDay: harita, simdi: degisimSimdi)),
      );
      expect(find.text('Bu aralıkta 1 günde kayıt var'), findsOneWidget);
      expect(find.text('Kaynak: ölçüm kayıtları'), findsOneWidget);
      expect(find.text('Güven: kayıttan sayım'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('degisim-aralik-ay')));
      await t.pump();
      expect(find.text('Bu aralıkta 1 günde kayıt var'), findsOneWidget);
    });

    testWidgets('kalın metin açıkken metin kalınlaşır', (t) async {
      Future<FontWeight?> a(bool kalin) async {
        await t.pumpWidget(
          MaterialApp(
            locale: const Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (c, ch) => MediaQuery(
              data: MediaQuery.of(c).copyWith(boldText: kalin),
              child: ch!,
            ),
            home: Scaffold(
              body: DegisimSatiri(
                simge: Icons.info,
                metin: 'Örnek',
                kaynak: 'K',
                guven: DegisimGuven.sayim,
              ),
            ),
          ),
        );
        return t
            .renderObject<RenderParagraph>(find.text('Örnek'))
            .text
            .style
            ?.fontWeight;
      }

      final normal = await a(false);
      final kalin = await a(true);
      expect(normal, isNot(FontWeight.bold));
      expect(kalin, FontWeight.bold);
    });
  });

  group('ekran: bayrak', () {
    testWidgets('bayrak AÇIK: bant + her içgörü satırında kaynak ve güven', (
      t,
    ) async {
      telefonYuzeyi(t, boyut: const Size(400, 3000));
      await t.pumpWidget(
        degisimKabugu(
          repo: await doluBeyin(),
          degisimler: true,
          simdi: degisimSimdi,
        ),
      );
      await cozumle(t);
      expect(find.byKey(const ValueKey('nehir-degisimler')), findsOneWidget);
      expect(find.text('Bu aralıkta 6 günde kayıt var'), findsOneWidget);
      // İçgörü satırı başına tam bir kaynak ve bir güven çipi (+ 1 sayım satırı).
      expect(find.text('UYKU × RUH HALI'), findsOneWidget);
      expect(find.text('Olası ilişki (nedensel değil)'), findsOneWidget);
      // L2-098: the shared data has 16 matched days (a card needs 14); the
      // week above still counts only its own 6 days.
      expect(find.textContaining('Kaynak: 16 ortak gün'), findsOneWidget);
      expect(find.byKey(const ValueKey('degisim-kaynak')), findsNWidgets(2));
      expect(find.byKey(const ValueKey('degisim-guven')), findsNWidgets(2));
    });

    testWidgets(
      'bayrak açık: güven yeni çipten ikinci kez okunmaz (tek okuma)',
      (t) async {
        final h = t.ensureSemantics();
        telefonYuzeyi(t, boyut: const Size(400, 3000));
        await t.pumpWidget(
          degisimKabugu(
            repo: await doluBeyin(),
            degisimler: true,
            simdi: degisimSimdi,
          ),
        );
        await cozumle(t);
        expect(find.bySemanticsLabel('Güven: yüksek'), findsNothing);
        expect(find.bySemanticsLabel('Güven: aday'), findsNothing);
        h.dispose();
      },
    );

    testWidgets(
      'bayrak KAPALI: eski akış — Değişimler öğesi yok, eski metinler var',
      (t) async {
        telefonYuzeyi(t, boyut: const Size(400, 3000));
        final repo = await doluBeyin();
        await t.pumpWidget(
          degisimKabugu(repo: repo, degisimler: false, simdi: degisimSimdi),
        );
        await cozumle(t);
        final kapali = _metinler(t);
        expect(find.byKey(const ValueKey('nehir-degisimler')), findsNothing);
        expect(find.byKey(const ValueKey('degisim-kaynak')), findsNothing);
        expect(find.text('Olası ilişki (nedensel değil)'), findsNothing);
        expect(find.text('UYKU × RUH HALI'), findsOneWidget);

        // Varsayılan (bayrak parametresi verilmeden) kapalı derlemede AYNI ağaç.
        await t.pumpWidget(
          const MaterialApp(
            locale: Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SizedBox.shrink(),
          ),
        );
        expect(const BrainInsightsScreen().degisimler, isFalse);
        // Açık akış, eski metinlerin üst kümesidir (hiçbir eski öğe kaybolmaz).
        await t.pumpWidget(
          degisimKabugu(repo: repo, degisimler: true, simdi: degisimSimdi),
        );
        await cozumle(t);
        final acik = _metinler(t);
        for (final m in kapali) {
          expect(acik, contains(m), reason: 'eski metin kayboldu: $m');
        }
      },
    );
  });
}
