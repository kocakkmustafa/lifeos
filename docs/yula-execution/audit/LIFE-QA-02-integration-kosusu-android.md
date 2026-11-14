# LIFE-QA-02 — integration_test Android koşusu (2026-11-14)

Cihaz: ortak AVD `YULA_API_37_2`, `emulator-5554`, model `sdk_gphone16k_arm64`, Android 17 (API 37). Kaynak: `origin/develop` a21c8a5c + yalnız test düzeltmesi. iOS koşusu: PR #276.
Komut: `flutter test integration_test/<dosya> -d emulator-5554` (dosya başına). Günlükler: `scratch/2026-11-14-life-qa-02-android/`.

| Dosya | Düzeltme öncesi (geçen/düşen) | Düzeltme sonrası (geçen/düşen/atlanan) | Süre (sonrası) |
|---|---|---|---|
| ai_gateway_native_test | 19 / 6 | 25 / 0 / 0 | 71 sn |
| app_test | 10 / 0 | (değişmedi) 10 / 0 / 0 | 177 sn |
| cross_domain_test | 6 / 0 | (değişmedi) 6 / 0 / 0 | 147 sn |
| manual_editor_native_test | 0 / 4 | 4 / 0 / 0 | 117 sn |
| manual_records_native_test | 3 / 4 | 7 / 0 / 0 | 244 sn |
| manual_restore_native_test | 0 / 2 | 2 / 0 / 0 | 198 sn |
| **Toplam** | 38 / 16 | **54 / 0 / 0** | |

iOS ile aynı toplam (54 geçen, 0 düşen). ai_gateway testi sentetik ağ + bellek içi veritabanı kullanıyor; gerçek ağ/anahtar gerekmedi.

## Bulgular

1. **Düşen 16 testin tek nedeni test yardımcısı (üretim hatası değil).** `onEvidence` içindeki `binding.takeScreenshot(name)` Android'de `Bad state: Call convertFlutterSurfaceToImage() before taking a screenshot` atıyor (`_callback_io.dart:88`). Düşenler sabit (flaky değil): iki ayrı koşuda ai_gateway'de aynı 6 test, manual_* dosyalarında aynı hata (10 oluşum). Yeniden koşuda aynı sonuç.
2. **Düzeltme denemesi: `convertFlutterSurfaceToImage()` + `pump()` Android API 37 emülatöründe ilk testte asılıyor** (15+ dk, sonuç yok; elle sonlandırıldı). Bu yüzden son düzeltme: `Platform.isAndroid` ise ekran görüntüsü atlanır (`integration_test/{ai_gateway,manual_editor,manual_records,manual_restore}_native_test.dart`, +5 satır/dosya). Davranış doğrulamaları (assert) aynen koşuyor; yalnız kanıt PNG'si Android'de alınmıyor, iOS'ta devam eder. `lib/` değişmedi.
3. **Ortak cihaz çakışması.** Başka bir oturum (JabLab/Braavolabs `sim-yukle`) uygulamasını ön plana alınca `app_test` 8+ dk asıldı (kesildi, yeniden koşuldu, geçti). Ortak cihazda eşzamanlı oturum koşusu testleri asabilir; günlük `app_test.hung-foreground-hijack.log`.
4. **Gradle derlemesi:** Flutter `assembleDebug` bu worktree'de hatasız tamamlandı (~47 sn, JDK/NDK sorunu yok). `sim-yukle` Android adımındaki önceki "Gradle" düşüşü bu depoda yeniden üretilemedi; o hata Expo/Braavolabs `assembleRelease` yoluna ait olabilir (doğrulanmadı).

## Kalan / doğrulanamadı
- Android'de ekran görüntüsü kanıtı (convertFlutterSurfaceToImage asılması) çözülmedi; ayrı inceleme gerekir (Flutter/integration_test sürümü ya da Impeller/16k sayfa emülatörü).
- Düzeltme sonrası `app_test` ve `cross_domain_test` yeniden koşulmadı (dosyalar değişmedi, ilk koşuda geçti).
