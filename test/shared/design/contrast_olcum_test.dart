// LIFE-UX-05f — token çifti kontrast ölçümü (WCAG AA): metin ≥4.5:1,
// simge/kenar ≥3:1. DEĞER DEĞİŞTİRMEZ; yalnız ölçer. Yetersiz çift çıkarsa
// [bilinenYetersiz] listesine NEDENİYLE yazılır ve kullanım yeri tasarım kararına
// taşınır (değer değişikliği ayrı bir karardır).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/shared/design/semantic_colors.dart';

double _oran(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + .05 : y + .05) / (x > y ? y + .05 : x + .05);
}

/// Yarı saydam yüzeyi taban üzerine opak hâle getirir.
Color _opak(Color ust, Color taban) => Color.alphaBlend(ust, taban);

/// Ölçülen ama eşiği karşılamayan çiftler ("palet/rol/yüzey" → neden).
const bilinenYetersiz = <String, String>{};

void main() {
  final paletler = <String, LifePalette>{
    'acik': LifePalette.light,
    'koyu': LifePalette.dark,
    'acik-yk': LifePalette.light.copyWith(highContrast: true),
    'koyu-yk': LifePalette.dark.copyWith(highContrast: true),
  };

  test('LIFE-A11Y-01: açık inkTertiary/bgInset ≥4.5 (0xFF6F667C)', () {
    for (final p in [
      LifePalette.light,
      LifePalette.light.copyWith(highContrast: true),
    ]) {
      expect(
        _oran(p.inkTertiary, _opak(p.bgInset, p.bgPrimary)),
        greaterThanOrEqualTo(4.5),
      );
      expect(_oran(p.inkTertiary, p.bgPrimary), greaterThanOrEqualTo(4.5));
    }
  });

  test('metin ≥4.5, simge/kenar ≥3 — rapor basılır', () {
    final yetersiz = <String>[];
    final satirlar = <String>[];
    void olc(String ad, double oran, double esik) {
      satirlar.add('${oran.toStringAsFixed(2)}  (≥$esik)  $ad');
      if (oran < esik) yetersiz.add(ad);
    }

    paletler.forEach((pAd, p) {
      final yuzeyler = <String, Color>{
        'bgPrimary': p.bgPrimary,
        'bgElevated': _opak(p.bgElevated, p.bgPrimary),
        'bgInset': _opak(p.bgInset, p.bgPrimary),
      };
      yuzeyler.forEach((yAd, y) {
        final metinler = <String, Color>{
          'inkPrimary': p.inkPrimary,
          'inkSecondary': p.inkSecondary,
          'inkTertiary': p.inkTertiary,
          'accent(metin)': p.accent,
        };
        metinler.forEach((m, c) => olc('$pAd/$m/$yAd', _oran(c, y), 4.5));
        final simgeler = <String, Color>{
          'outline': p.outline,
          'success': p.success,
          'warning': p.warning,
          'danger': p.danger,
          'domainHealth': p.domainHealth,
          'domainFinance': p.domainFinance,
          'domainEducation': p.domainEducation,
          'domainLife': p.domainLife,
          'domainVehicle': p.domainVehicle,
        };
        simgeler.forEach((m, c) => olc('$pAd/$m/$yAd', _oran(c, y), 3));
      });
      olc('$pAd/onAccent/accent', _oran(p.onAccent, p.accent), 4.5);
      olc(
        '$pAd/inkPrimary/accentSoft',
        _oran(p.inkPrimary, _opak(p.accentSoft, p.bgPrimary)),
        4.5,
      );
    });
    // Rapor bu ölçüm testinin çıktısıdır.
    // ignore: avoid_print
    print('KONTRAST RAPORU\n${satirlar.join('\n')}');
    final beklenmeyen = [
      for (final k in yetersiz)
        if (!bilinenYetersiz.containsKey(k)) k,
    ];
    expect(beklenmeyen, isEmpty, reason: 'yetersiz çiftler: $beklenmeyen');
  });
}
