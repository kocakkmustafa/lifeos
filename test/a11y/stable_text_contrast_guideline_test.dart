import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/stable_text_contrast_guideline.dart';

/// LIFE-240: kovalı kontrast denetiminin hem platformdan bağımsız olduğunu
/// hem de gerçek düşük kontrastı yakaladığını (gevşemediğini) kanıtlar.

const int _text = 0x545B68FF; // LifePalette.inkSecondary (açık tema)
const int _linuxEdge = 0xC1BFD1FF; // uzak CI'da seçilen "açık" renk

/// Auth "E-POSTA" etiketinin çevresindeki degrade zemine benzer, titreşimle
/// dağılmış zemin: R 218–221, G 213–219, B 233–237 aralığında 140 ayrı renk,
/// her biri en çok 7 piksel (macOS ölçümü: 136 ayrı renk, en sığı 40).
List<int> _ditheredGround() {
  final pixels = <int>[];
  for (var r = 218; r <= 221; r++) {
    for (var g = 213; g <= 219; g++) {
      for (var b = 233; b <= 237; b++) {
        final rgba = (r << 24) | (g << 16) | (b << 8) | 0xFF;
        pixels.addAll(List<int>.filled(7, rgba));
      }
    }
  }
  return pixels;
}

/// Flutter'ın [textContrastGuideline]ındaki TAM renk histogramı seçimi
/// (açık/koyu ayrımı HSL açıklığı ortalamasıyla, her tarafta en sık renk).
double _exactModeRatio(List<int> pixels) {
  final histogram = <int, int>{};
  for (final p in pixels) {
    histogram[p] = (histogram[p] ?? 0) + 1;
  }
  Color color(int rgba) => Color.fromARGB(
    255,
    (rgba >> 24) & 0xFF,
    (rgba >> 16) & 0xFF,
    (rgba >> 8) & 0xFF,
  );
  var sum = 0.0;
  for (final e in histogram.entries) {
    sum += HSLColor.fromColor(color(e.key)).lightness * e.value;
  }
  final avg = sum / pixels.length;
  MapEntry<int, int>? light;
  MapEntry<int, int>? dark;
  for (final e in histogram.entries) {
    final l = HSLColor.fromColor(color(e.key)).lightness;
    if (l <= avg) {
      if (e.value > (dark?.value ?? 0)) dark = e;
    } else if (e.value > (light?.value ?? 0)) {
      light = e;
    }
  }
  final lc = color(light!.key).computeLuminance();
  final dc = color(dark!.key).computeLuminance();
  return (lc + 0.05) / (dc + 0.05);
}

void main() {
  group('bucketedContrast', () {
    test('Linux kenar pikseli zemini geçince tam histogram yanılır, kovalı '
        'histogram gerçek zemini bulur', () {
      final pixels = [
        ..._ditheredGround(),
        ...List<int>.filled(60, _linuxEdge),
        ...List<int>.filled(996, _text),
      ];
      // Uzak CI'daki düşüş yeniden üretilir: tam histogram kenarı seçer.
      expect(_exactModeRatio(pixels), closeTo(3.79, 0.05));

      final report = bucketedContrast(pixels)!;
      expect(report.light.r * 255, inInclusiveRange(218, 221));
      expect(report.light.g * 255, inInclusiveRange(213, 219));
      expect(report.light.b * 255, inInclusiveRange(233, 237));
      expect(report.ratio, greaterThanOrEqualTo(4.5));
    });

    test('gerçek düşük kontrast düz zeminde yakalanır', () {
      final pixels = [
        ...List<int>.filled(900, 0x9A9A9AFF),
        ...List<int>.filled(900, _text),
      ];
      expect(bucketedContrast(pixels)!.ratio, lessThan(4.5));
    });

    test('gerçek düşük kontrast titreşimli zeminde de yakalanır', () {
      final pixels = <int>[];
      for (var v = 0xAE; v <= 0xB4; v++) {
        pixels.addAll(
          List<int>.filled(130, (v << 24) | (v << 16) | (v << 8) | 0xFF),
        );
      }
      pixels.addAll(List<int>.filled(900, _text));
      final ratio = bucketedContrast(pixels)!.ratio;
      expect(ratio, lessThan(4.5));
      expect(_exactModeRatio(pixels), lessThan(4.5));
    });

    test('kovaya düşen kenar pikselleri oranı yalnız düşürür', () {
      final clean = [
        ...List<int>.filled(900, 0xDBD8EBFF),
        ...List<int>.filled(900, _text),
      ];
      final withEdges = [...clean, ...List<int>.filled(80, 0xD3D0E3FF)];
      expect(
        bucketedContrast(withEdges)!.ratio,
        lessThanOrEqualTo(bucketedContrast(clean)!.ratio),
      );
    });
  });

  test('kova içi eğik dağılımda oran en sık gerçek renge göre gevşemez', () {
    // Kova 0xA0–0xAF: en sık renk 0xA0 (koyu uç), çoğu piksel daha açık.
    // Ortalama tek başına modun üstüne çıkar; temsilci modda kalmalı.
    final pixels = <int>[
      ...List<int>.filled(200, 0xA0A0A0FF),
      for (var v = 0xA1; v <= 0xAF; v++)
        ...List<int>.filled(60, (v << 24) | (v << 16) | (v << 8) | 0xFF),
      ...List<int>.filled(900, _text),
    ];
    final report = bucketedContrast(pixels)!;
    expect(report.light, const Color(0xFFA0A0A0));
    expect(report.ratio, lessThanOrEqualTo(_exactModeRatio(pixels) + 1e-9));
  });

  group('StableTextContrastGuideline (widget)', () {
    Future<Evaluation> evaluate(WidgetTester tester, Color fg, Color bg) async {
      final h = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: ColoredBox(
            color: bg,
            child: Center(
              child: Text(
                'Kontrast',
                style: TextStyle(color: fg, fontSize: 14),
              ),
            ),
          ),
        ),
      );
      final result = await stableTextContrastGuideline.evaluate(tester);
      h.dispose();
      return result;
    }

    testWidgets('düşük kontrast düşer', (tester) async {
      final result = await evaluate(
        tester,
        const Color(0xFF9E9E9E),
        const Color(0xFFFFFFFF),
      );
      expect(result.passed, isFalse);
      expect(
        result.reason,
        contains('Expected contrast ratio of at least 4.5'),
      );
    });

    testWidgets('yeterli kontrast geçer', (tester) async {
      final result = await evaluate(
        tester,
        const Color(0xFF545B68),
        const Color(0xFFEDEFF3),
      );
      expect(result.passed, isTrue);
    });
  });

  group('birleşmiş satır (LIFE-019 ekranlar-3)', () {
    // Dokunulabilir satır başlık + alt başlığı tek anlam düğümünde birleştirir
    // (etiket "Başlık\nSoluk alt satır"); alt satırın karşıtlığı düşük.
    Future<(Evaluation, Evaluation)> evaluate(WidgetTester tester) async {
      final h = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: Colors.white,
            body: ListTile(
              onTap: () {},
              title: const Text(
                'Başlık',
                style: TextStyle(color: Color(0xFF15171C), fontSize: 14),
              ),
              subtitle: const Text(
                'Soluk alt satır',
                style: TextStyle(color: Color(0xFFAAAAAA), fontSize: 14),
              ),
            ),
          ),
        ),
      );
      final eski = await stableTextContrastGuideline.evaluate(tester);
      final yeni = await allVisibleTextContrastGuideline.evaluate(tester);
      h.dispose();
      return (eski, yeni);
    }

    testWidgets('anlam ağacı denetimi birleşmiş satırı atlar, tüm-metin '
        'denetimi yakalar', (tester) async {
      final (eski, yeni) = await evaluate(tester);
      expect(eski.passed, isTrue, reason: 'bilinen boşluk: satır ölçülmez');
      expect(yeni.passed, isFalse);
      expect(yeni.reason, contains('Expected contrast ratio of at least 4.5'));
    });

    testWidgets('tüm-metin denetimi hiç metin ölçmezse düşer', (tester) async {
      final h = tester.ensureSemantics();
      await tester.pumpWidget(
        const MaterialApp(home: ColoredBox(color: Colors.white)),
      );
      final sonuc = await allVisibleTextContrastGuideline.evaluate(tester);
      h.dispose();
      expect(sonuc.passed, isFalse);
      expect(sonuc.reason, contains('no visible Text was measured'));
    });
  });
}
