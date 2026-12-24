// L12.2 adversarial bulgusu — BULUT AI KİLL-SWITCH'İ DELİKSİZ OLMALI.
//
// `AiConfig.cloudAiEnabled` store build'lerinde false ve `apiKey` boştur; buna
// rağmen İKİ yol bayrağı hiç okumadan kullanıcının kişisel metnini
// generativelanguage.googleapis.com'a POST ediyordu:
//   • `AiParseService.parse()` — AI günlük girişi (kullanıcı tetikler)
//   • `SmartMemoryService.checkForWeeklySummary()` — `app_shell` içinden HER
//     AÇILIŞTA koşulsuz; 7 not birikince ham not metnini gönderiyordu
//
// Anahtar boş olduğu için Google 400 döner (cevap gelmez) AMA İSTEK GÖVDESİ
// ZATEN GÖNDERİLMİŞTİR. Uygulamanın kendi vaadi bunun tersini söylüyor:
// "sorularınız ve günlükleriniz cihazdan çıkmaz".
//
// Bu dosya kapıyı kilitler: bayrak kapalıyken ağa çıkılmaz.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/config/ai_config.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';

void main() {
  test('varsayılan build bulut AI KAPALI olmalı (store gerçeği)', () {
    expect(
      AiConfig.cloudAiEnabled,
      isFalse,
      reason: 'store build --dart-define olmadan derlenir',
    );
    expect(AiConfig.isConfigured, isFalse);
  });

  test('bulut kapalıyken parse() AĞA ÇIKMADAN reddeder', () async {
    // Ağ çağrısına ulaşsaydı test ortamında HTTP 400/soket hatası alırdık.
    // Kapı doğru kurulmuşsa istek hiç oluşturulmaz.
    const svc = AiParseService();
    final input = AiInput(
      sourceType: 'text',
      rawText: 'bugün çok yoruldum, 2 saat matematik çalıştım',
      createdAt: DateTime(2026, 7, 25),
      localId: 'test-1',
    );

    await expectLater(
      svc.parse(input),
      throwsA(
        isA<AiParseException>().having(
          (e) => e.isCloudDisabled,
          'isCloudDisabled',
          isTrue,
        ),
      ),
    );
  });

  test('kill-switch hatası ham hata DEĞİL, tanınabilir bir durum', () {
    // Ekran bunu "❌ API error 400" gibi değil, dürüst bir açıklamayla
    // sunabilsin diye ayırt edilebilir olmalı.
    const disabled = AiParseException.cloudDisabled();
    expect(disabled.isCloudDisabled, isTrue);

    final other = AiParseException('API error 400');
    expect(other.isCloudDisabled, isFalse);
  });
}
