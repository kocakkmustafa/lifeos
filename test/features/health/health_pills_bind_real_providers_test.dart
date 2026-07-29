// v2 B1 (denetim 2026-07-29) — kaynak-sözleşme testi.
//
// Hata: /health hub'ının pill fonksiyonları (Antrenman/Beslenme/İlaç/Kan)
// KOŞULSUZ `_emptyPill(...)` döndürüyordu — kullanıcı kayıt girmiş olsa bile
// hub hep boş görünüyordu; gerçek veri yalnız şablon-akışından ulaşılan
// detay ekranlarındaydı. Yorum "gerçek veri gelene kadar dürüst boş" diyordu
// ama YANLIŞTI: veri OLSA BİLE boştu.
//
// Yazma→provider zinciri zaten log_flows_l051 + split_brain_l043 testlerinde
// gerçek Hive ile kilitli. Bu test ÜÇÜNCÜ kapıyı kilitler: pill gövdesi o
// kanonik provider'ı gerçekten OKUMAK zorunda. Tam ekranı pompalamak
// HealthHero/HealthConnect zinciri yüzünden ağır olduğundan repo geleneğindeki
// kaynak-sözleşme deseni kullanılır (bkz. L-020 çip sözleşmesi). Bilinen
// sınır (L-066 ailesi): metin-tabanlıdır; provider adı değişirse testi de
// güncellemek gerekir — bilinçli kabul.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final src =
      File('lib/features/health/health_screen.dart').readAsStringSync();

  const bindings = {
    '_workoutList': 'trainingEntriesProvider',
    '_nutritionList': 'nutritionRecordsProvider',
    '_medicationList': 'medsManagementProvider',
    '_bloodworkList': 'bloodworkEntriesProvider',
    // P1-2 (adversarial tur 2026-07-29): bu pill önce "yazarı yok" diye
    // stub bırakılmıştı; iddia ÇÜRÜTÜLDÜ (üç canlı yazar + Home'da görünen
    // veri). Kapıya alındı ki aynı yanlış öncül geri gelmesin.
    '_sleepList': 'sleepEntriesProvider',
  };

  for (final entry in bindings.entries) {
    test('${entry.key} kanonik provider\'ı (${entry.value}) okur', () {
      expect(
        src.contains('ref.watch(${entry.value})'),
        isTrue,
        reason: '${entry.key} artık ${entry.value} okumuyor — pill yeniden '
            'koşulsuz boş-duruma mı döndü?',
      );
      expect(
        RegExp('${entry.key}\\(\\)\\s*=>\\s*_emptyPill').hasMatch(src),
        isFalse,
        reason: '${entry.key} koşulsuz boş-durum stub\'ına geri dönmüş — '
            'veri olsa bile boş görünür (B1 regresyonu)',
      );
    });
  }

  test('uyku pill\'i "bu sürümde açık değil" DEMEZ (yanlış öncül regresyonu)',
      () {
    final tr = File('lib/l10n/app_tr.arb').readAsStringSync();
    expect(tr.contains('Uyku takibi bu sürümde henüz açık değil'), isFalse,
        reason: 'uyku YAZARLARI var (/today/health/sleep · hızlı yakalama · '
            'AI günlük) ve veri Home ekranında görünüyor — bu metin yalandı');
  });

  test('hub sheet LOG ekranlarına doğrudan giriş taşır', () {
    // Eskiden /health/workout ve /health/nutrition yalnız şablon-uygulama
    // otomatik yönlendirmesinden ulaşılabiliyordu.
    expect(src.contains("route: '/health/workout'"), isTrue);
    expect(src.contains("route: '/health/nutrition'"), isTrue);
  });
}
