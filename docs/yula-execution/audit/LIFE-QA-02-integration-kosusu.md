# LIFE-QA-02 — integration_test koşusu (2026-11-14)

Kaynak: `origin/develop` @ `a21c8a5c`. Komut: `flutter test integration_test/<dosya> -d <udid>`, dosya başına ayrı koşu.
Cihaz: ortak simülatör **YULA iPhone** (iPhone 18 Pro Max, `iPhone19,3`, iOS 27.0). Başka simülatör açılmadı.

| Dosya | Platform | Cihaz + OS | Geçen | Atlanan | Düşen | Süre | Not |
|---|---|---|---|---|---|---|---|
| ai_gateway_native_test | iOS sim | YULA iPhone, iOS 27.0 | 25 | 0 | 0 | 119 sn | Sentetik ağ + bellek içi DB; gerçek çağrı/anahtar yok (testler "HTTP'den önce düşer" doğrular). Koşturuldu. |
| app_test | iOS sim | YULA iPhone, iOS 27.0 | 10 | 0 | 0 | 222 sn | |
| cross_domain_test | iOS sim | YULA iPhone, iOS 27.0 | 6 | 0 | 0 | 122 sn | |
| manual_editor_native_test | iOS sim | YULA iPhone, iOS 27.0 | 4 | 0 | 0 | 118 sn | |
| manual_records_native_test | iOS sim | YULA iPhone, iOS 27.0 | 7 | 0 | 0 | 192 sn | |
| manual_restore_native_test | iOS sim | YULA iPhone, iOS 27.0 | 2 | 0 | 0 | 77 sn | |
| helpers/ (enter_text_with_focus, pump_app) | - | - | - | - | - | - | Test dosyası değil; yukarıdaki testlerce kullanılır. |

Toplam: 54 geçen, 0 atlanan, 0 düşen. Düşen olmadığı için ikinci koşu (flaky/sabit ayrımı) yapılmadı.

## Android
Android emülatörü tanımlı (`YULA_API_37_2`) ancak ortak simülatör kuralı (yeni cihaz boot etmeme) nedeniyle açılmadı; Android koşusu yapılmadı. Android için ayrı bir bilet gerekir.

## Notlar
- `pod install` taze worktree'de başarılı; Runner için CocoaPods xcconfig uyarısı önceden var (Release.xcconfig), koşuyu etkilemedi.
- Birkaç eklenti için "Swift Package Manager desteği yok" uyarısı çıkıyor (bilgi amaçlı).
- Loglar: `scratch/2026-11-14-life-qa-02/<dosya>.log` (repo dışı).
- `lib/` değişikliği yok.
