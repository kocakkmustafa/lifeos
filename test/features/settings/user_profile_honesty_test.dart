// P0 SÖZLEŞMESİ — profil ekranı: mock yok, sahte kaydetme yok.
//
// 2026-07-25 canlı UI turunda bulundu (Ben → "Kimliğin"):
//  · Form kullanıcının GİRMEDİĞİ verilerle açılıyordu — "Kullanici",
//    user@lifeos.app, Erkek, 175 cm, 75 kg, A+ (medical-device beyanlı
//    uygulamada SAĞLIK verisi).
//  · "Kaydet" hiçbir şey yazmıyordu: `// Simulate save` + 600 ms sahte
//    gecikme + "Profil güncellendi" BAŞARI mesajı. Kullanıcı gerçek
//    boy/kilo/kan grubu/kronik hastalık girip onay alıyor, veri kayboluyordu.
//
// Kaynak-seviyesi sözleşme: mock sabitler ve sahte-kaydetme deseni geri
// gelemez. (Kalıcılığın kendisi HiveService testleriyle korunur.)
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // Yalnız KOD taranır: açıklama yorumları eski mock metinlerini bilerek
  // anıyor (tarihsel kayıt), sözleşme onlara değil koda dair.
  final src = File(
    'lib/features/settings/user_profile_screen.dart',
  ).readAsLinesSync().where((l) => !l.trimLeft().startsWith('//')).join('\n');

  test('REGRESYON: mock profil sabitleri render edilmez', () {
    for (final mock in [
      "text: 'Kullanici'",
      "user@lifeos.app",
      "text: '175'",
      "text: '75'",
    ]) {
      expect(src.contains(mock), isFalse, reason: '$mock mock kalıntısı');
    }
  });

  test('REGRESYON: sahte kaydetme deseni yok', () {
    expect(src.contains('Simulate save'), isFalse);
    // Metot TANIMINDAN başla — çağrı yeri (`onPressed: _handleSave`)
    // dosyada daha önce geçiyor ve gövdeyi yanlış kesiyordu.
    final save = src.substring(src.indexOf('Future<void> _handleSave'));
    final body = save.substring(0, save.indexOf('\n  }'));
    expect(
      body.contains('HiveService.writeUserProfile'),
      isTrue,
      reason: 'kaydet gerçekten yazmalı',
    );
    expect(
      body.contains('Future.delayed'),
      isFalse,
      reason: 'sahte gecikme = iş yapılıyor izlenimi',
    );
  });

  test('cinsiyet etiketleri lokalize (hardcoded TR değil)', () {
    expect(src.contains("['Erkek', 'Kadin', 'Diger']"), isFalse);
    expect(src.contains('settingsProfileGenderMale'), isTrue);
  });
}
