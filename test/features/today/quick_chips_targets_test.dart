// DEFTER L-020 sözleşmesi: Today'deki hızlı çipler tür-özel hedefe gider.
//
// 2026-07-25 canlı UI turu: altı çip de (+kilo/+öğün/+işlem/+pomodoro/+ruh/
// +km) aynı `/quick-add`'e gidiyordu; tıklanan TÜR bilgisi taşınmıyordu.
// O ekran "sabitlenmiş izleyici" listeliyor, yeni kullanıcıda hiç olmadığı
// için "Sabitlenmiş kategori yok" boş durumu geliyor ve sabitlemeye giden
// aksiyon da yok → ana ekranda ALTI ölü affordance.
//
// Bu test kaynak-seviyesinde sözleşmeyi kilitler: çip listesi tür-özel
// rotalar taşımalı ve hiçbiri jenerik /quick-add'e düşmemeli.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final src = File('lib/features/today/today_screen.dart').readAsStringSync();
  final chipBlock = src.substring(src.indexOf('Widget _quickChips'));
  final block = chipBlock.substring(0, chipBlock.indexOf('\n  }'));

  test('REGRESYON: hiçbir çip jenerik /quick-add\'e gitmez', () {
    expect(block.contains("'/quick-add'"), isFalse,
        reason: 'jenerik hedef yeni kullanıcıda çıkmaz sokakla bitiyordu');
  });

  test('altı çipin her biri kendi ekranına bağlı', () {
    for (final route in const [
      '/health/body-measurements', // + kilo
      '/today/health/diet', //        + öğün
      '/finance/quick-entry', //      + işlem
      '/education/pomodoro', //       + pomodoro
      '/today/mood', //               + ruh
      '/assets', //                   + km
    ]) {
      expect(block.contains("'$route'"), isTrue,
          reason: '$route çip hedefi kayboldu');
    }
  });
}
