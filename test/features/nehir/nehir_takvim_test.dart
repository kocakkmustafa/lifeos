// LIFE-UX-05b: takvim — gün↔hafta, tarih atlama, elle çizilen ay ızgarası,
// Premium sınırı (rota kapısı değişmez). Tarihler bugünden türetilir.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/features/nehir/nehir_zaman.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

import 'nehir_test_harness.dart';

const _tr = NehirStrings.tr;

DateTime _gun(int fark) {
  final b = nehirBugun();
  return DateTime(b.year, b.month, b.day + fark);
}

Finder _hucre(DateTime g, {String onek = 'nehir-hucre-'}) =>
    find.byKey(ValueKey('$onek${nehirGunAnahtari(g)}'));

void main() {
  group('ay ızgarası (saf)', () {
    test('artık yıl: Şubat 2024 = 29, 2025 = 28, 2000 = 29, 2100 = 28', () {
      int gunler(int y) => nehirAyHucreleri(DateTime(y, 2, 1)).nonNulls.length;
      expect(gunler(2024), 29);
      expect(gunler(2025), 28);
      expect(gunler(2000), 29);
      expect(gunler(2100), 28);
    });

    test('haftanın ilk günü Pazartesi: boşluk = weekday-1; 7 katı', () {
      // 1 Şub 2024 Perşembe → 3 boşluk; 1 Nis 2024 Pazartesi → 0 boşluk.
      final sub = nehirAyHucreleri(DateTime(2024, 2, 1));
      expect(sub.takeWhile((h) => h == null).length, 3);
      expect(sub.length % 7, 0);
      expect(
        nehirAyHucreleri(DateTime(2024, 4, 1)).first,
        DateTime(2024, 4, 1),
      );
      for (var m = 1; m <= 12; m++) {
        final h = nehirAyHucreleri(DateTime(2026, m, 1));
        expect(h.length % 7, 0, reason: 'ay $m');
        expect(h.nonNulls.first.day, 1);
        expect(h.nonNulls.last, DateTime(2026, m + 1, 0));
      }
    });

    test('ay sınırı: yıl dönümü ve gün kısılması', () {
      expect(nehirAyKaydir(DateTime(2026, 12, 15), 1), DateTime(2027, 1, 1));
      expect(nehirAyKaydir(DateTime(2026, 1, 15), -1), DateTime(2025, 12, 1));
      expect(nehirAyaAtla(DateTime(2024, 1, 31), 1), DateTime(2024, 2, 29));
      expect(nehirAyaAtla(DateTime(2025, 1, 31), 1), DateTime(2025, 2, 28));
      expect(nehirAyaAtla(DateTime(2026, 12, 31), 1), DateTime(2027, 1, 31));
    });
  });

  group('Semantics tap eylemi (ekran okuyucu)', () {
    testWidgets('gün hücresi ve bağlantılar semantics.tap ile çalışır', (
      t,
    ) async {
      final o = bellekOrtami();
      final h = t.ensureSemantics();
      final r = await pumpNehir(t, o, ekRotalar: ['/monthly', '/weekly']);
      final c = kapsayici(t);
      c.read(nehirZoomProvider.notifier).sec(NehirZoom.ay);
      await t.pumpAndSettle();
      final hedef = DateTime(_gun(0).year, _gun(0).month, 1);
      await t.ensureVisible(_hucre(hedef));
      t.semantics.tap(
        find.semantics.byLabel(RegExp('^${_tr.dateTitle(hedef)}, ')),
      );
      await t.pumpAndSettle();
      expect(c.read(nehirSeciliGunProvider), hedef);
      expect(c.read(nehirZoomProvider), NehirZoom.gun);

      c.read(nehirZoomProvider.notifier).sec(NehirZoom.ay);
      await t.pumpAndSettle();
      t.semantics.tap(find.semantics.byLabel('Aylık Özet'));
      await t.pumpAndSettle();
      expect(r.state.uri.path, '/monthly');
      r.pop();
      await t.pumpAndSettle();

      c.read(nehirZoomProvider.notifier).sec(NehirZoom.hafta);
      await t.pumpAndSettle();
      t.semantics.tap(find.semantics.byLabel('Hafta özeti'));
      await t.pumpAndSettle();
      expect(r.state.uri.path, '/weekly');
      h.dispose();
    });
  });

  group('hücre boyutu', () {
    Future<void> olc(WidgetTester t, Size boyut, {required bool tam}) async {
      final o = bellekOrtami();
      await pumpNehir(t, o, boyut: boyut);
      final c = kapsayici(t);
      for (final z in [NehirZoom.ay, NehirZoom.hafta]) {
        c.read(nehirZoomProvider.notifier).sec(z);
        await t.pumpAndSettle();
        final hucreler = find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('nehir-hucre-'),
        );
        expect(hucreler, findsWidgets);
        final en = (boyut.width - 24) / 7;
        for (final e in hucreler.evaluate()) {
          final sz = t.getSize(find.byWidget(e.widget));
          expect(sz.height, greaterThanOrEqualTo(48));
          expect(
            sz.width,
            tam ? greaterThanOrEqualTo(48) : greaterThanOrEqualTo(en - 0.01),
          );
        }
        expect(t.takeException(), isNull);
      }
    }

    testWidgets(
      '360x800 hücre >=48x48',
      (t) => olc(t, const Size(360, 800), tam: true),
    );
    testWidgets(
      '393x852 hücre >=48x48',
      (t) => olc(t, const Size(393, 852), tam: true),
    );
    testWidgets(
      '320x800: en geniş değer, taşma yok',
      (t) => olc(t, const Size(320, 800), tam: false),
    );
  });

  group('ay satır sayısı (sabit değerler)', () {
    test('Ağustos 2026 = 6 satır, Şubat 2027 = 4 satır', () {
      expect(nehirAyHucreleri(DateTime(2026, 8, 1)).length ~/ 7, 6);
      expect(nehirAyHucreleri(DateTime(2027, 2, 1)).length ~/ 7, 4);
    });
  });

  group('2000–2100 sınırı', () {
    IconButton dugme(WidgetTester t, String k) =>
        t.widget<IconButton>(find.byKey(ValueKey(k)));

    testWidgets('ay ‹ › sınırda pasif, içeride aktif', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o);
      final c = kapsayici(t);
      c.read(nehirZoomProvider.notifier).sec(NehirZoom.ay);
      c.read(nehirSeciliGunProvider.notifier).sec(DateTime(2000, 1, 10));
      await t.pumpAndSettle();
      expect(dugme(t, 'nehir-ay-baslik-onceki').onPressed, isNull);
      expect(dugme(t, 'nehir-ay-baslik-sonraki').onPressed, isNotNull);
      c.read(nehirSeciliGunProvider.notifier).sec(DateTime(2100, 12, 10));
      await t.pumpAndSettle();
      expect(dugme(t, 'nehir-ay-baslik-sonraki').onPressed, isNull);
      expect(dugme(t, 'nehir-ay-baslik-onceki').onPressed, isNotNull);
    });

    testWidgets('hafta ‹ › sınırda pasif', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o);
      final c = kapsayici(t);
      c.read(nehirZoomProvider.notifier).sec(NehirZoom.hafta);
      c.read(nehirSeciliGunProvider.notifier).sec(DateTime(2000, 1, 5));
      await t.pumpAndSettle();
      expect(dugme(t, 'nehir-hafta-onceki').onPressed, isNull);
      c.read(nehirSeciliGunProvider.notifier).sec(DateTime(2100, 12, 30));
      await t.pumpAndSettle();
      expect(dugme(t, 'nehir-hafta-sonraki').onPressed, isNull);
      expect(dugme(t, 'nehir-hafta-onceki').onPressed, isNotNull);
    });
  });

  group('gün ↔ hafta', () {
    testWidgets('segment gün→hafta→gün; hafta ‹ › 7 gün kaydırır', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o);
      final c = kapsayici(t);
      await t.tap(find.byKey(const ValueKey('nehir-zoom-hafta')));
      await t.pumpAndSettle();
      expect(c.read(nehirZoomProvider), NehirZoom.hafta);

      await t.tap(find.byKey(const ValueKey('nehir-hafta-sonraki')));
      await t.pumpAndSettle();
      expect(c.read(nehirSeciliGunProvider), _gun(7));
      expect(c.read(nehirZoomProvider), NehirZoom.hafta);
      await t.tap(find.byKey(const ValueKey('nehir-hafta-onceki')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('nehir-hafta-onceki')));
      await t.pumpAndSettle();
      expect(c.read(nehirSeciliGunProvider), _gun(-7));

      await t.tap(find.byKey(const ValueKey('nehir-zoom-gun')));
      await t.pumpAndSettle();
      expect(c.read(nehirZoomProvider), NehirZoom.gun);
      expect(c.read(nehirSeciliGunProvider), _gun(-7));
      expect(find.text(_tr.dateTitle(_gun(-7))), findsOneWidget);
    });

    testWidgets('Hafta özeti mevcut /weekly rotasına gider', (t) async {
      final o = bellekOrtami();
      final r = await pumpNehir(t, o, ekRotalar: ['/weekly']);
      await t.tap(find.byKey(const ValueKey('nehir-zoom-hafta')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('nehir-hafta-ozeti')));
      await t.pumpAndSettle();
      expect(find.text('HEDEF:/weekly'), findsOneWidget);
      expect(r.state.uri.path, '/weekly');
    });
  });

  group('tarih atlama sayfası', () {
    Future<void> ac(WidgetTester t) async {
      await t.tap(find.byKey(const ValueKey('nehir-tarih-ikon')));
      await t.pumpAndSettle();
    }

    testWidgets('Yarın çipi: seçili gün yarın, gün görünümü, sayfa kapanır; '
        'todayDateProvider değişmez', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o);
      final c = kapsayici(t);
      final today = c.read(todayDateProvider);
      c.read(nehirZoomProvider.notifier).sec(NehirZoom.ay);
      await t.pumpAndSettle();
      await ac(t);
      await t.tap(find.byKey(const ValueKey('nehir-git-cip-yarin')));
      await t.pumpAndSettle();
      expect(c.read(nehirSeciliGunProvider), _gun(1));
      expect(c.read(nehirZoomProvider), NehirZoom.gun);
      expect(find.byKey(const ValueKey('nehir-git-kapat')), findsNothing);
      expect(find.text(_tr.dateTitle(_gun(1))), findsOneWidget);
      expect(c.read(todayDateProvider), today);
    });

    testWidgets('Gelecek hafta / Gelecek ay / Bugün çipleri', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o);
      final c = kapsayici(t);
      await ac(t);
      await t.tap(find.byKey(const ValueKey('nehir-git-cip-hafta')));
      await t.pumpAndSettle();
      expect(c.read(nehirSeciliGunProvider), _gun(7));
      await ac(t);
      await t.tap(find.byKey(const ValueKey('nehir-git-cip-ay')));
      await t.pumpAndSettle();
      expect(c.read(nehirSeciliGunProvider), nehirAyaAtla(_gun(0), 1));
      await ac(t);
      await t.tap(find.byKey(const ValueKey('nehir-git-cip-bugun')));
      await t.pumpAndSettle();
      expect(c.read(nehirSeciliGunProvider), _gun(0));
    });

    testWidgets('ızgarada ay ileri + gün dokun = o güne git (≤3 dokunuş)', (
      t,
    ) async {
      final o = bellekOrtami();
      await pumpNehir(t, o);
      final c = kapsayici(t);
      await ac(t);
      await t.tap(find.byKey(const ValueKey('nehir-git-ay-sonraki')));
      await t.pumpAndSettle();
      final ay = nehirAyKaydir(_gun(0), 1);
      expect(find.text(_tr.monthTitle(ay)), findsOneWidget);
      final hedef = DateTime(ay.year, ay.month, 10);
      await t.tap(_hucre(hedef, onek: 'nehir-git-hucre-'));
      await t.pumpAndSettle();
      expect(c.read(nehirSeciliGunProvider), hedef);
      expect(find.text(_tr.dateTitle(hedef)), findsOneWidget);
    });

    testWidgets('negatif: Kapat seçili günü değiştirmez', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o);
      final c = kapsayici(t);
      c.read(nehirSeciliGunProvider.notifier).sec(_gun(3));
      await t.pumpAndSettle();
      await ac(t);
      await t.tap(find.byKey(const ValueKey('nehir-git-ay-onceki')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('nehir-git-kapat')));
      await t.pumpAndSettle();
      expect(c.read(nehirSeciliGunProvider), _gun(3));
      expect(find.byKey(const ValueKey('nehir-git-kapat')), findsNothing);
    });

    testWidgets('geçmiş tarihe de atlanır', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o);
      final c = kapsayici(t);
      await ac(t);
      await t.tap(find.byKey(const ValueKey('nehir-git-ay-onceki')));
      await t.pumpAndSettle();
      final ay = nehirAyKaydir(_gun(0), -1);
      await t.tap(
        _hucre(DateTime(ay.year, ay.month, 1), onek: 'nehir-git-hucre-'),
      );
      await t.pumpAndSettle();
      expect(c.read(nehirSeciliGunProvider), DateTime(ay.year, ay.month, 1));
      expect(find.text(_tr.pastInfo), findsOneWidget);
    });
  });

  group('ay görünümü', () {
    testWidgets('‹ › ayı gezer, seçili gün değişmez; hücre dokunma = git', (
      t,
    ) async {
      final o = bellekOrtami();
      await pumpNehir(t, o);
      final c = kapsayici(t);
      c.read(nehirZoomProvider.notifier).sec(NehirZoom.ay);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('nehir-ay-baslik-sonraki')));
      await t.pumpAndSettle();
      final ay = nehirAyKaydir(_gun(0), 1);
      expect(find.text(_tr.monthTitle(ay)), findsOneWidget);
      expect(c.read(nehirSeciliGunProvider), _gun(0));
      final hedef = DateTime(ay.year, ay.month, 20);
      final h = _hucre(hedef);
      await t.ensureVisible(h);
      await t.tap(h);
      await t.pumpAndSettle();
      expect(c.read(nehirSeciliGunProvider), hedef);
      expect(c.read(nehirZoomProvider), NehirZoom.gun);
    });

    testWidgets('Semantics: bugün etiketi (seçili bayrakla), hedef ≥48dp', (
      t,
    ) async {
      final o = bellekOrtami();
      final h = t.ensureSemantics();
      await pumpNehir(t, o);
      kapsayici(t).read(nehirZoomProvider.notifier).sec(NehirZoom.ay);
      await t.pumpAndSettle();
      expect(
        find.bySemanticsLabel(RegExp('${_tr.dateTitle(_gun(0))}, .*bugün')),
        findsOneWidget,
      );
      final boyut = t.getSize(_hucre(_gun(0)));
      expect(boyut.height, greaterThanOrEqualTo(48));
      expect(boyut.width, greaterThanOrEqualTo(48));
      for (final k in ['onceki', 'sonraki']) {
        expect(
          t.getSize(find.byKey(ValueKey('nehir-ay-baslik-$k'))).shortestSide,
          greaterThanOrEqualTo(48),
        );
      }
      h.dispose();
    });

    testWidgets('textScaler 2.0: ay + sayfa + hafta taşmaz', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o, metinOlcegi: 2, boyut: const Size(400, 800));
      final c = kapsayici(t);
      c.read(nehirZoomProvider.notifier).sec(NehirZoom.ay);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      c.read(nehirZoomProvider.notifier).sec(NehirZoom.hafta);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.tap(find.byKey(const ValueKey('nehir-tarih-ikon')));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  });

  group('Premium sınırı (mevcut davranış)', () {
    testWidgets('Aylık Özet /monthly rotasına gider (kapı rotadadır)', (
      t,
    ) async {
      final o = bellekOrtami();
      final r = await pumpNehir(t, o, ekRotalar: ['/monthly']);
      kapsayici(t).read(nehirZoomProvider.notifier).sec(NehirZoom.ay);
      await t.pumpAndSettle();
      final b = find.byKey(const ValueKey('nehir-aylik-ozet'));
      await t.ensureVisible(b);
      await t.tap(b);
      await t.pumpAndSettle();
      expect(r.state.uri.path, '/monthly');
    });

    test('/monthly kapısı ve Nehir kodu: yeni kapı eklenmedi/kaldırılmadı', () {
      final router = File('lib/app/router.dart').readAsStringSync();
      expect(
        RegExp(
          r"path: '/monthly',\s*builder:[^;]*PremiumFeatureGate\(",
        ).hasMatch(router),
        isTrue,
      );
      for (final f in Directory('lib/features/nehir').listSync()) {
        if (f is! File) continue;
        expect(
          f.readAsStringSync().contains('PremiumFeatureGate'),
          isFalse,
          reason: f.path,
        );
      }
    });
  });
}
