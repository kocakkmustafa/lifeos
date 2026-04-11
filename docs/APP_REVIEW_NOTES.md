# App Review Notes — LifeOS

## Demo Hesap

Login gerekmez. Uygulama ilk açılışta onboarding akışını gösterir ve doğrudan kullanılabilir. Tüm veriler cihaz üzerinde saklanır.

## Test Talimatları

1. Uygulamayı açın → Splash ekranı → Onboarding (5 sayfa) → Home
2. Alt navigasyondan Today sekmesine gidin → Morning Check-in yapın
3. Settings > Sağlık > Uyku Takibi — kayıt ekleyin
4. Settings > Finans > yeni gelir/gider girin
5. Settings > Eğitim > Pomodoro zamanlayıcıyı başlatın
6. Journal sekmesinde yeni yazı oluşturun
7. Analytics sekmesinde grafikleri görüntüleyin
8. Settings > Premium ile abonelik planlarını görüntüleyin

## Özel Notlar

- **AI Koç:** Cihaz üzerinde Gemma 4 modeli kullanır. İlk yüklemede model indirmesi gerekebilir (~2GB).
- **Sağlık Verisi:** Uygulama HealthKit veya Google Fit entegrasyonu KULLANMAZ. Tüm veriler manuel girilir.
- **Bluetooth:** Kullanılmaz.
- **Konum:** Yalnızca hava durumu sorgusu için opsiyonel olarak kullanılır.
- **Kamera/Mikrofon:** Kullanılmaz.
- **Tıbbi Disclaimer:** Sağlık ekranlarında "Bu uygulama tıbbi tanı sağlamaz" uyarısı mevcuttur.
- **Hesap Silme:** Ayarlar > Hesabı Sil ile tüm veriler kalıcı olarak silinir (App Store gereksinimi).

## Metadata

- Minimum iOS: 16.0
- Minimum Android: API 24 (Android 7.0)
- Desteklenen diller: Türkçe (birincil), İngilizce
- Kategori: Health & Fitness
