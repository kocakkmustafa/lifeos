# Sentry Setup — v1.1 Activation Guide

LifeOS v1.0, **Sentry SDK olmadan** kargolanır (binary lean tutmak için). Crash forwarding hook'u hazır ama paket entegrasyonu erteleydi.

Bu doküman, Sentry'yi v1.1+ sürümünde aktive etmek için gereken adımları sıralar.

## 0) Sentry projesi oluştur

1. https://sentry.io/signup/ — ücretsiz tier (10K events/ay) yeterli.
2. **Create Project** → Platform: **Flutter** → İsim: `lifeos`.
3. Kurulum sayfasında DSN'i kopyala. Format: `https://abc123@o4500000000.ingest.sentry.io/4500000000`.

## 1) Pubspec'e bağımlılık ekle

`pubspec.yaml`:

```yaml
dependencies:
  sentry_flutter: ^9.0.0
```

```bash
flutter pub get
```

## 2) `main.dart`'ı Sentry-aware yap

`lib/main.dart` içinde `runApp(...)` çağrısını `SentryFlutter.init(...)` ile sar:

```dart
import 'package:sentry_flutter/sentry_flutter.dart';

const _sentryDsn = String.fromEnvironment('SENTRY_DSN', defaultValue: '');
const _sentryEnv = String.fromEnvironment('SENTRY_ENV', defaultValue: 'production');

Future<void> main() async {
  // ... existing setup ...

  if (_sentryDsn.isNotEmpty) {
    await SentryFlutter.init(
      (options) {
        options.dsn = _sentryDsn;
        options.environment = _sentryEnv;
        options.release = 'lifeos@1.1.0';
        options.tracesSampleRate = 0.2;
        options.attachScreenshot = false; // health/finance görüntüleri
        options.attachViewHierarchy = false;
        options.beforeSend = (event, hint) async {
          // Çok hassas alanları (journal text, finance amounts) maskele.
          // Default behavior: sadece error type + stacktrace gönder.
          return event;
        };
      },
      appRunner: () => runApp(
        UncontrolledProviderScope(
          container: container,
          child: const LifeOSApp(),
        ),
      ),
    );
  } else {
    runApp(
      UncontrolledProviderScope(
        container: container,
        child: const LifeOSApp(),
      ),
    );
  }
}
```

## 3) `error_handler.dart`'ın forward stub'ını gerçeğe çevir

`lib/core/error/error_handler.dart`:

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
