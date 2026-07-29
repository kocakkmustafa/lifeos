import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:lifeos/app/app.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/app_health_logger.dart';
import 'package:lifeos/core/services/connectivity_service.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/services/performance_logger.dart';
import 'package:lifeos/core/error/error_handler.dart';
import 'package:lifeos/core/utils/startup_tracker.dart';
import 'package:lifeos/app/di/health_integration_providers.dart';
import 'package:lifeos/app/di/home_widget_providers.dart';

import 'package:flutter_gemma/flutter_gemma.dart' show FlutterGemma;
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database_factory.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/integrations/flutter_gemma_local_ai_service.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/brain/integrations/record_audio_capture_service.dart';
import 'package:lifeos/features/brain/integrations/image_picker_photo_capture_service.dart';
import 'package:lifeos/features/brain/integrations/public_data_gateway.dart';
import 'package:lifeos/features/brain/integrations/http_public_data_gateway.dart';

final kAppLaunchTime = DateTime.now();

/// HuggingFace erişim token'ı (gated Gemma + EmbeddingGemma indirme için).
/// `--dart-define=HUGGINGFACE_TOKEN=hf_...` ile geçilir; boşsa cihaz-içi AI
/// model indirmesi başarısız olur ve [LocalAiService] güvenli boş yola düşer.
/// FlutterGemma.initialize boot'ta token boş olsa bile güvenle çağrılır.
const String _kHuggingFaceToken = String.fromEnvironment(
  'HUGGINGFACE_TOKEN',
  defaultValue: '',
);

/// Cihaz-içi AI model profili — `--dart-define=GEMMA_PROFILE=basic|standard|full`.
/// Boş → varsayılan **standard** (Gemma 4 E2B). Flagship'te tam çok-modlu (E4B +
/// native ses) testi için `full`; ≤4GB cihaz için `basic` (1B). (İleride cihaz-RAM
/// otomatik tiering'i bunun yerini alabilir.)
const String _kGemmaProfile = String.fromEnvironment(
  'GEMMA_PROFILE',
  defaultValue: '',
);

/// Dış public-veri anahtarları: CoinGecko (kripto) + Finnhub (ABD hisse YEDEĞİ +
/// 2. haber kaynağı). Hisse/haber Yahoo'dan KEYSİZ de gelir; hava (Open-Meteo) +
/// kur (Frankfurter) zaten keysiz. Hepsi opsiyonel — anahtarsız da çalışır. PII
/// taşımaz (yalnız public fiyat/haber); externalData yeteneği (Tam katman) altında.
const String _kCoinGeckoKey = String.fromEnvironment(
  'COINGECKO_API_KEY',
  defaultValue: '',
);
const String _kFinnhubKey = String.fromEnvironment(
  'FINNHUB_API_KEY',
  defaultValue: '',
);

/// Sentry DSN injected at build time via `--dart-define=SENTRY_DSN=<dsn>`.
/// Empty string disables Sentry — used in CI / local dev so we don't pollute
/// the production project with synthetic errors.
const String _kSentryDsn = String.fromEnvironment(
  'SENTRY_DSN',
  defaultValue: '',
);

/// Build-time channel marker — drives Sentry environment tagging and gating
/// non-debug-only features (telemetry sample rates etc.).
const String _kBuildEnv = String.fromEnvironment(
  'BUILD_ENV',
  defaultValue: kReleaseMode ? 'production' : 'development',
);

Future<void> main() async {
  StartupTracker.start(); // T0

  AppHealthLogger? logger;
  var isLogging = false;

  void safeLog(
    String tag,
    String message,
    Object error,
    StackTrace? stackTrace,
  ) {
    if (isLogging) return;
    isLogging = true;
    try {
      logger?.logError(tag, message, error, stackTrace);
    } catch (logError, logStackTrace) {
      if (kDebugMode) {
        debugPrint('Failed to log error: $logError');
        debugPrint(logStackTrace.toString());
      }
    } finally {
      isLogging = false;
    }
  }

  // ── Global Error Listeners ──
  FlutterError.onError = (FlutterErrorDetails details) {
    if (kDebugMode) {
      FlutterError.presentError(details);
    }
    ErrorHandler.handle(details.exception, details.stack);
    safeLog(
      'flutter',
      'unhandled flutter error',
      details.exception,
      details.stack,
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    ErrorHandler.handle(error, stack);
    safeLog('platform', 'unhandled platform error', error, stack);
    return true;
  };

  Future<void> bootstrap() async {
    WidgetsFlutterBinding.ensureInitialized();
    StartupTracker.mark('T1: Binding initialized');

    // ── Init connectivity monitor (fast, non-blocking) ──
    unawaited(ConnectivityService.init());

    // ── Init local storage (Deferred to BootScreen) ──
    // ── Init Supabase (deferred to prevent blocking cold start) ──
    unawaited(
      Future(() async {
        if (!kE2E) {
          try {
            final initialized = await SupabaseService.initialize();
            if (initialized) {
              try {
                await SyncService.startBackground();
              } catch (_) {}
            }
          } catch (_) {}
        }
      }),
    );

    // ── LifeOS v2 "beyin" entegrasyonu (additif + güvenli) ──
    // Şifreli kalıcı beyin DB'si + cihaz-içi AI (flutter_gemma) override'ları.
    // HER adım graceful: brain açılmazsa/AI init patlasa bile uygulama AÇILIR.
    //
    // v2 B4 (denetim 2026-07-29): eskiden üç ağır await SERİ koşuyordu —
    // initializeDateFormatting (tüm locale sembolleri) → beyin DB açılışı
    // (keychain round-trip + SQLCipher SELECT 1) → FlutterGemma.initialize.
    // İlk frame üçünün TOPLAMINI bekliyordu. Üçü birbirinden bağımsız →
    // paralel koşarlar; soğuk açılış en yavaş tekine iner. (Beynin runApp
    // SONRASINA tam ertelenmesi ayrı bir iş: override'lar container kurulumunda
    // gerektiği için async-provider refaktörü ister — DEFTER'e kayıtlı.)
    final brainOverrides = <Override>[];
    Future<void> initLocaleData() async {
      // DateFormat/NumberFormat'ın aktif locale'de ay adı/ayraç üretebilmesi
      // için sembol verisi (yoksa non-en locale'lerde LocaleDataException).
      await initializeDateFormatting();
    }

    Future<void> initBrainWiring() async {
      try {
        // 1) Şifreli BrainDatabase (sqlite3mc + AppDatabase ile aynı anahtar).
        //    Açılış başarısızsa factory kendi içinde in-memory'ye düşer.
        final BrainOpenResult brainOpen = await openEncryptedBrainDatabase();
        brainOverrides.addAll(
          persistentBrainOverrides(brainOpen.db, mode: brainOpen.mode),
        );

        // 2) Cihaz-içi AI motorunu (flutter_gemma) DI'a tak. Stub-güvenli:
        //    model/token yokken tüm çağrılar güvenli boş döner → override her
        //    zaman güvenli (model indirmesi ileride lazy ensureReady ile olur).
        brainOverrides.add(
          localAiServiceProvider.overrideWith(
            (ref) => FlutterGemmaLocalAiService(
              profile: gemmaProfileFromName(_kGemmaProfile),
            ),
          ),
        );

        // 2b) Gerçek cihaz YAKALAMA impl'lerini DI'a tak: sesli Z-rapor (kayıt +
        //     STT) + yemek fotoğrafı. Stub-güvenli: izin reddi/iptal → null döner,
        //     üst katman güvenle ele alır (uygulama ASLA patlamaz). Native izin
        //     metinleri Info.plist'te hazır (mikrofon/foto/kamera). Konum/geofence
        //     servisi UI'sı gelince ayrıca aktive edilecek.
        brainOverrides.add(
          audioCaptureServiceProvider.overrideWith(
            (ref) => RecordAudioCaptureService(),
          ),
        );
        brainOverrides.add(
          photoCaptureServiceProvider.overrideWith(
            (ref) => ImagePickerPhotoCaptureService(),
          ),
        );

        // 2c) Dış public-veri ağ geçidini GERÇEK HTTP impl'iyle tak (stub yerine).
        //     Anahtarlar dart-define'dan; anahtarsız sağlayıcı zarifçe null döner
        //     (keysiz Open-Meteo/Frankfurter yine çalışır). PII'siz public veri
        //     (fiyat/haber/hava/kur); externalData yeteneği (Tam katman) altında.
        brainOverrides.add(
          publicDataGatewayProvider.overrideWith(
            (ref) => HttpPublicDataGateway.network(
              config: PublicDataConfig(
                coinGeckoKey: _kCoinGeckoKey.isEmpty ? null : _kCoinGeckoKey,
                finnhubKey: _kFinnhubKey.isEmpty ? null : _kFinnhubKey,
              ),
            ),
          ),
        );
      } catch (e, s) {
        // Beyin yığını kurulamazsa override'sız devam et (in-memory varsayılanlar
        // brain_providers.dart'tan gelir) — uygulama yine açılır.
        ErrorHandler.handle(e, s);
        if (kDebugMode) {
          debugPrint('[Brain] Boot wiring skipped (graceful). Error: $e');
        }
      }
    }

    // flutter_gemma çalışma zamanını boot'ta BİR KEZ başlat. Token boş olsa
    // da güvenli (init yalnız servis kaydı yapar; model indirmez). try/catch
    // ile sarılı — başarısızlık uygulamayı engellemez.
    Future<void> initGemma() async {
      try {
        await FlutterGemma.initialize(
          huggingFaceToken: _kHuggingFaceToken.isEmpty
              ? null
              : _kHuggingFaceToken,
        );
      } catch (e, s) {
        ErrorHandler.handle(e, s);
        if (kDebugMode) {
          debugPrint('[Brain] FlutterGemma.initialize failed (graceful): $e');
        }
      }
    }

    // v2 B4: üç bağımsız hazırlık PARALEL — her biri kendi içinde graceful,
    // Future.wait bu yüzden asla fırlatmaz.
    await Future.wait([initLocaleData(), initBrainWiring(), initGemma()]);

    // ── Build provider tree and run app ──
    final container = ProviderContainer(
      overrides: [
        ...healthIntegrationOverrides,
        ...brainOverrides,
        // v2 L9.2 mühür fix (P1) — merkezî widget-mutasyon kancası.
        ...homeWidgetWiringOverrides,
      ],
    );
    StartupTracker.mark('T2: Composition root ready');

    // ── Faz 1.7: rehydrate routine reminder notifications ──
    // OS notification schedulers (Android AlarmManager, iOS
    // UNUserNotificationCenter) both wipe pending notifications on device
    // reboot; Android also wipes them on app force-stop/update. Without a
    // rehydrate on every cold boot, reminders silently stop firing until
    // the user happens to re-save a routine. Fire-and-forget (unawaited)
    // so this never delays first paint; every failure mode inside is
    // caught so it can never crash app launch.
    unawaited(_rehydrateRoutineNotifications(container));

    logger = container.read(appHealthLoggerProvider);

    final initDuration = DateTime.now()
        .difference(kAppLaunchTime)
        .inMilliseconds;
    container
        .read(performanceLoggerProvider.notifier)
        .logDuration('Cold Start (runApp)', initDuration);

    StartupTracker.mark('T4: runApp called');
    runApp(
      UncontrolledProviderScope(container: container, child: const LifeOSApp()),
    );
  }

  Future<void> runWithSentry() async {
    await SentryFlutter.init((options) {
      options.dsn = _kSentryDsn;
      options.environment = _kBuildEnv;
      // Conservative sampling to keep quota low while capturing meaningful
      // signal; bump after we have baseline data.
      options.tracesSampleRate = kReleaseMode ? 0.2 : 1.0;
      options.attachStacktrace = true;
      options.enableAutoNativeBreadcrumbs = true;
      // Privacy-first: never ship user PII to Sentry.
      options.sendDefaultPii = false;
      options.beforeSend = (event, hint) {
        // Honour the in-app crash-reporting opt-out (Settings › Privacy):
        // when off, drop the event entirely. Defaults ON; reads safely even
        // before the meta box is open (see HiveService).
        if (!HiveService.readCrashReportingEnabled()) return null;
        // Strip obvious PII envelopes before transmission. The wider
        // PII filtering layer lives in core/error/error_handler.dart.
        event.user = null;
        return event;
      };
      // Same opt-out for performance transactions.
      options.beforeSendTransaction = (transaction, hint) {
        if (!HiveService.readCrashReportingEnabled()) return null;
        return transaction;
      };
    }, appRunner: bootstrap);
  }

  await runZonedGuarded(
    () async {
      if (_kSentryDsn.isNotEmpty) {
        await runWithSentry();
      } else {
        await bootstrap();
      }
    },
    (error, stackTrace) {
      ErrorHandler.handle(error, stackTrace);
      safeLog('zone', 'unhandled async error', error, stackTrace);
      if (_kSentryDsn.isNotEmpty) {
        Sentry.captureException(error, stackTrace: stackTrace);
      }
    },
  );
}

/// Faz 1.7: re-arms every persisted routine's reminder notification on app
/// boot. [RoutineNotificationService.rehydrateAll] itself is idempotent
/// (cancel-then-recreate per routine, reusing the same [schedule] path the
/// routine builder and onboarding use) and no-ops when notification
/// permission isn't granted — so it's safe to call unconditionally on every
/// launch, not just after onboarding.
///
/// Local storage is intentionally NOT opened in [main]'s `bootstrap()` —
/// `BootScreen` (mounted by `runApp`) owns `HiveService.init()` plus the
/// plaintext→encrypted DB migration (`DatabaseBootManager` /
/// `MigrationOrchestrator`), which must finish before anything queries
/// `AppDatabase`. Querying earlier could race that migration (Drift's lazy
/// connection would create the encrypted file on first touch, making the
/// migrator believe migration already happened). So this waits for
/// [DatabaseBootManager] to report [DbBootStatus.success] before touching
/// the routines table, bounded so a stuck/failed boot (RecoveryScreen)
/// can't poll forever in the background.
Future<void> _rehydrateRoutineNotifications(ProviderContainer container) async {
  try {
    // init() is otherwise only called from the onboarding "enable
    // reminders" step. On relaunch (no onboarding replay) the notification
    // CHANNEL must be re-created before rehydrate can schedule — but pass
    // requestPermission:false so this boot path never fires the OS permission
    // prompt out of context (onboarding still owns the contextual ask).
    // Idempotent by contract, internally try/catch-guarded.
    final notifSvc = container.read(routineNotificationServiceProvider);
    await notifSvc.init(requestPermission: false);

    const pollInterval = Duration(milliseconds: 500);
    const maxAttempts = 60; // ~30s ceiling — generous for a slow migration
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final status = DatabaseBootManager.status;
      if (status == DbBootStatus.success) {
        await notifSvc.rehydrateAll();
        // v2 L9.2 — widget canlı kalsın: soğuk boot'ta bir kez ana ekran
        // widget'ını günceller (fire-and-forget, hatası burayı etkilemez).
        unawaited(container.read(homeWidgetServiceProvider).updateToday());
        return;
      }
      final stillBooting =
          status == DbBootStatus.idle ||
          status == DbBootStatus.loading ||
          status == DbBootStatus.migrating;
      if (!stillBooting) {
        // Terminal failure (RecoveryScreen is showing) — DB isn't safe to
        // touch; skip rehydrate for this launch rather than wait forever.
        if (kDebugMode) {
          debugPrint(
            '[Notifications] rehydrate skipped — DB boot failed ($status)',
          );
        }
        return;
      }
      await Future.delayed(pollInterval);
    }
    if (kDebugMode) {
      debugPrint('[Notifications] rehydrate skipped — DB boot timed out');
    }
  } catch (e, s) {
    ErrorHandler.handle(e, s);
    if (kDebugMode) {
      debugPrint('[Notifications] rehydrate failed (graceful): $e');
    }
  }
}
