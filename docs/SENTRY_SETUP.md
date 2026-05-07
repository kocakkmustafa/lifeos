# Sentry Setup — Activation Guide (v1.0+)

LifeOS, `sentry_flutter` paketi ile birlikte kargolanır. SDK koddadır
(`lib/core/services/sentry_service.dart`), ancak `SENTRY_DSN`
env-variable'ı **boş bırakıldığında SDK hiç başlatılmaz** — debug
build'lerde ve DSN'siz CI'da Sentry tamamen kapalıdır.

Aktivasyon = `--dart-define=SENTRY_DSN=...` ile build almak. Aşağıdaki
adımlar bunun bir defalık kurulumunu özetler.

## 0) Sentry projesi oluştur

1. https://sentry.io/signup/ — ücretsiz tier (10K events/ay) yeterli.
2. **Create Project** → Platform: **Flutter** → İsim: `lifeos`.
3. Kurulum sayfasında DSN'i kopyala. Format: `https://abc123@o4500000000.ingest.sentry.io/4500000000`.

## 1) Pubspec bağımlılığı (zaten kurulu)

`pubspec.yaml` → `sentry_flutter: ^9.7.0` v1.0.0+1'de **zaten ekli**.
Yeni bir machine'de:

```bash
flutter pub get
```

## 2) `main.dart` entegrasyonu (zaten yapıldı)

`lib/main.dart` artık `SentryService.init(...)` ile sarmalanmış. Tüm
hata kaynaklarından (`FlutterError.onError`, `PlatformDispatcher.onError`,
`runZonedGuarded`) `SentryService.capture(...)` çağrılır. DSN boşsa
hiçbiri Sentry'ye gitmez.

İlgili dosyalar:

- `lib/core/services/sentry_service.dart` — env-bazlı init + scrubber
- `lib/main.dart` — `SentryService.init(() => runZonedGuarded(...))`

PII gönderilmez (`sendDefaultPii = false`). Breadcrumb data alanları
`beforeSend` içinde temizlenir (kullanıcı içeriği taşıma riski olduğu
için). Trace sample rate %10.

## 3) Eski stub (geçersiz, atlayabilirsiniz)

Önceki sürümlerde `error_handler.dart`'ta Sentry forward stub'ı vardı.
Artık `main.dart` doğrudan `SentryService.capture()` çağırıyor. Yeni
hata kaynağı eklemek isterseniz oradaki pattern'i takip edin:

```dart
import 'package:sentry_flutter/sentry_flutter.dart';

static void _forwardToSentry(Object error, StackTrace? stack) {
  Sentry.captureException(error, stackTrace: stack);
}
```

## 4) Build & deploy

```bash
flutter build appbundle --release \
  --dart-define=SENTRY_DSN=https://...@sentry.io/... \
  --dart-define=SENTRY_ENV=production \
  --dart-define=GEMINI_API_KEY=... \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_ANON_KEY=...
```

**iOS:**
```bash
flutter build ipa --release \
  --dart-define=SENTRY_DSN=... \
  --dart-define=SENTRY_ENV=production \
  ...
xcrun altool --upload-app -f build/ios/ipa/LifeOS.ipa --apiKey ... --apiIssuer ...
```

## 5) GitHub Actions integration

`.github/workflows/release.yml` içine `SENTRY_DSN`'i secret olarak ekle:

1. GitHub repo → Settings → Secrets and variables → Actions → New repository secret
2. Name: `SENTRY_DSN`, Value: DSN URL
3. Workflow'da:
   ```yaml
   - name: Build APK
     run: flutter build appbundle --release --dart-define=SENTRY_DSN=${{ secrets.SENTRY_DSN }}
   ```

## 6) Source map / debug symbols upload (önerilir)

Sembol upload ile crash'lerin satır numarasıyla görünür:

```bash
# iOS dSYM
flutter build ipa --release ...
sentry-cli upload-dif build/ios/archive/Runner.xcarchive/dSYMs/

# Android symbols
flutter build appbundle --release ...
sentry-cli upload-dif build/app/intermediates/merged_native_libs/release/out/lib/
```

## 7) Doğrulama

Uygulamayı debug build'le aç, "Tanı / Crash Test" düğmesine bas (Settings → Diagnostics):

```dart
ErrorHandler.handle(Exception('Sentry test crash'), StackTrace.current);
```

Sentry dashboard'da event görünmeli (tipik 30 saniye gecikme).

## Veri gizliliği uyarısı

Sentry payload'larında **kullanıcı içeriği yok** (journal metni, finance tutarları, sağlık verileri). Sadece:
- Hata sınıfı + mesajı
- Stack trace (kod satırları)
- Cihaz modeli, OS sürümü, app versiyonu
- Türkiye saat dilimi

Bu, [Privacy Policy](https://kocakkmustafa.github.io/lifeos-policies/privacy.html) madde 3.2 (Teknik Loglar) kapsamına girer.

---

**Aktivasyon için tahmini süre:** ~30 dakika (hesap aç → DSN al → 3 dosya değiştir → build).
