import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';
import 'package:lifeos/app/di/mcp_providers.dart';

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:lifeos/app/after_database_opens.dart';
import 'package:lifeos/app/app.dart';
import 'package:lifeos/app/router.dart' show router;
import 'package:lifeos/features/chat/chat_entry.dart' show ChatEntryOrigin;
import 'package:lifeos/features/chat/chat_launch.dart';
import 'package:lifeos/app/private_data_boundary.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/services/app_health_logger.dart';
import 'package:lifeos/core/storage/backup_exclusion.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/storage/guest_legacy_rows.dart';
import 'package:lifeos/core/services/connectivity_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/services/performance_logger.dart';
import 'package:lifeos/core/error/error_handler.dart';
import 'package:lifeos/core/rust/rust_core.dart';
import 'package:lifeos/core/utils/startup_tracker.dart';
import 'package:lifeos/app/di/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/app/di/health_integration_providers.dart';
import 'package:lifeos/app/di/home_widget_providers.dart';
import 'package:lifeos/app/di/smart_question_draft_wiring.dart';
import 'package:lifeos/features/today/domain/quick_capture_launch.dart';
import 'package:lifeos/app/quick_capture_binding.dart';
import 'package:lifeos/app/watch_intent_binding.dart';
import 'package:lifeos/app/assistant_intent_binding.dart';
import 'package:lifeos/features/today/domain/shared_capture_inbox.dart';
import 'package:lifeos/features/today/domain/receipt_scan_service.dart';
import 'package:lifeos/features/today/integrations/receipt_scan_platform.dart';
import 'package:home_widget/home_widget.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';

import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database_factory.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/brain/integrations/record_audio_capture_service.dart';
import 'package:lifeos/features/brain/integrations/image_picker_photo_capture_service.dart';
import 'package:lifeos/features/brain/integrations/public_data_gateway.dart';
import 'package:lifeos/features/legal/health_permissions_rationale.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';

/// Android Health Connect's public, offline policy entrypoint. Intentionally
/// separate from main(): no personal storage, account, AI or telemetry bootstrap.
@pragma('vm:entry-point')
void healthPermissionsRationale() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HealthPermissionsRationaleApp());
}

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
  // Main-entry to this runApp boundary only: not OS launch, presented frame
  // or a usable screen. Keep elapsed time independent of wall-clock changes.
  final bootstrapClock = Stopwatch()..start();
  StartupTracker.start(); // T0

  AppHealthLogger? Function()? currentLogger;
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
      currentLogger?.call()?.logError(tag, message, error, stackTrace);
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
    // Only the stored session is read here; its first request waits until
    // the consent records were read (StartNetworkGate, L2-024).
    unawaited(
      Future(() async {
        if (!kE2E) {
          try {
            await SyncService.startBackground();
          } catch (_) {}
        }
      }),
    );

    // ── LifeOS v2 "beyin" entegrasyonu (additif + güvenli) ──
    // Şifreli kalıcı beyin DB'si. AI gateway ayrı, varsayılanı kapalı DI katmanında.
    // HER adım graceful: brain açılmazsa/AI init patlasa bile uygulama AÇILIR.
    //
    // v2 B4 (denetim 2026-07-29): eskiden üç ağır await SERİ koşuyordu —
    // initializeDateFormatting (tüm locale sembolleri) → beyin DB açılışı
    // (keychain round-trip + SQLCipher SELECT 1). Yerel model başlatılmaz.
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
          persistentBrainOverrides(
            brainOpen.db,
            mode: brainOpen.mode,
            reopen: openEncryptedBrainDatabase,
          ),
        );

        // AI uses the disabled-by-default gateway provider in app/di.
        // No local model initialization, download or automatic document upload.

        // 2b) Gerçek cihaz YAKALAMA impl'lerini DI'a tak: sesli Z-rapor (kayıt +
        //     STT) + yemek fotoğrafı. Stub-güvenli: izin reddi/iptal → null döner,
        //     üst katman güvenle ele alır (uygulama ASLA patlamaz). Native izin
        //     metinleri Info.plist'te hazır (mikrofon/foto/kamera). Konum/geofence
        //     servisi UI'sı gelince ayrıca aktive edilecek.
        brainOverrides.add(persistentAudioCaptureOverride());
        brainOverrides.add(
          photoCaptureServiceProvider.overrideWith(
            (ref) => ImagePickerPhotoCaptureService(),
          ),
        );
        // FK6: fiş tarama — kamera + cihazdaki OCR; görüntü saklanmaz.
        brainOverrides.add(
          receiptScanServiceProvider.overrideWith(
            (ref) => ReceiptScanService(
              ImagePickerReceiptSource(),
              const PlatformReceiptTextReader(),
            ),
          ),
        );

        // 2c) Dış public-veri ağ geçidini GERÇEK HTTP impl'iyle tak (stub yerine).
        //     Anahtarsız sağlayıcı zarifçe null döner
        //     (keysiz Open-Meteo/Frankfurter yine çalışır). PII'siz public veri
        //     (fiyat/haber/hava/kur); externalData yeteneği (Tam katman) altında.
        brainOverrides.add(
          publicDataGatewayProvider.overrideWith(
            (ref) => ref.watch(byokPublicDataGatewayProvider),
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

    await Future.wait([initLocaleData(), initBrainWiring()]);

    // ── Build provider tree and run app ──
    final container = ProviderContainer(
      overrides: [
        ...healthIntegrationOverrides,
        ...consentOverrides,
        ...brainOverrides,
        // v2 L9.2 mühür fix (P1) — merkezî widget-mutasyon kancası.
        ...homeWidgetWiringOverrides,
        // L2-100: the smart question's answer as a chat draft (story slice).
        ...smartQuestionDraftOverrides(),
      ],
    );
    StartupTracker.mark('T2: Composition root ready');
    container.read(privateDataErasureProvider);
    // L2-168: keys of external connections that ended leave the device.
    unawaited(dropEndedMcpKeysAtStart(container));
    // L2-169: revocations that waited for the server, for their own account.
    bindPendingMcpRevokes(container);
    // LIFE-155: sunucudaki rıza kaydı yerel karardan geride kaldıysa (geri
    // çekme gidemedi), o hesap oturum açınca eşitlenir. Bekleyen yoksa ağ
    // çağrısı yok.
    container.listen<String?>(consentAccountIdProvider, (_, id) {
      if (id != null) {
        unawaited(container.read(consentServiceProvider).retryPending());
      }
    }, fireImmediately: true);

    // ── Faz 1.7: rehydrate routine reminder notifications ──
    // OS notification schedulers (Android AlarmManager, iOS
    // UNUserNotificationCenter) both wipe pending notifications on device
    // reboot; Android also wipes them on app force-stop/update. Without a
    // rehydrate on every cold boot, reminders silently stop firing until
    // the user happens to re-save a routine. Fire-and-forget (unawaited)
    // so this never delays first paint; every failure mode inside is
    // caught so it can never crash app launch.
    unawaited(runAfterDatabaseOpens(container));
    // LIFE-142: a plain backup folder written by an older build gets the
    // "not in the iPhone backup" flag too. Flag only: nothing is deleted.
    unawaited(_keepDataOutOfDeviceBackup());
    unawaited(
      const GratitudeJournalStore().migrateAllDays().catchError((Object _) {}),
    );
    _listenQuickCapture(container);
    bindWatchIntents(
      container,
      openChat: () => _openChat(container, ChatEntryOrigin.watch),
    );
    bindAssistantIntents(
      container,
      openChat: () => _openChat(container, ChatEntryOrigin.assistant),
      openSearch: () => unawaited(router.push<void>('/search')),
      openSettings: () => unawaited(router.push<void>('/settings')),
    );
    _listenSharedCapture(container);

    // Do not retain an erased logger or create a new one mid-wipe.
    currentLogger = () => BackupLifecycle.isWiping
        ? null
        : container.read(appHealthLoggerProvider);

    final initDuration = bootstrapClock.elapsedMilliseconds;
    container
        .read(performanceLoggerProvider.notifier)
        .logDuration('Bootstrap before runApp', initDuration);

    // L2-022: before anybody can sign in.
    GuestLegacyRows.listen(
      authEvents: container.read(authServiceProvider).onAuthStateChange,
    );

    StartupTracker.mark('T4: before runApp');
    runApp(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => PrivateDataBoundary(
            locale: ref.watch(localePreferencesProvider).locale,
            themeMode: ref.watch(appearancePreferencesProvider).themeMode,
            child: const LifeOSApp(),
          ),
        ),
      ),
    );

    // LIFE-204: after the first frame, so that loading costs the start nothing.
    // start() never throws; without the library the Dart code stays in use.
    // Listening, not reading: erasing private data rebuilds every provider.
    unawaited(
      WidgetsBinding.instance.waitUntilFirstFrameRasterized.then(
        (_) => container.listen(
          rustCoreProvider,
          (_, core) => unawaited(core.start()),
          fireImmediately: true,
        ),
      ),
    );
  }

  // Sentry (incl. native crash handlers) starts only after BootScreen reads
  // the stored crash-reporting consent as ON (CrashReportingRuntime).
  CrashReportingRuntime.configure(dsn: _kSentryDsn, environment: _kBuildEnv);

  await runZonedGuarded(
    () async {
      await bootstrap();
    },
    (error, stackTrace) {
      ErrorHandler.handle(error, stackTrace);
      safeLog('zone', 'unhandled async error', error, stackTrace);
      if (CrashReportingRuntime.isRunning) {
        Sentry.captureException(error, stackTrace: stackTrace);
      }
    },
  );
}

/// LIFE-142, L2-026: flags the app's data and a plain backup folder written by
/// an older build as "not in the device backup" (iOS). Flag only; nothing is
/// deleted. Never throws.
Future<void> _keepDataOutOfDeviceBackup() async {
  try {
    if (!Platform.isIOS) return;
    await BackupExclusion.applyToAppData();
    await BackupExclusion.applyTo(await getApplicationDocumentsDirectory());
  } catch (_) {
    // Never blocks launch; the next start applies the flag again.
  }
}

/// LIFE-UI-09c: paylaşım / "anlat" girişleri sohbeti açar (zaten açıksa
/// yeniden itmez; sohbet sayfası sağlayıcıları kendisi tüketir).
/// L2-086: her dış yol kendi kökeniyle tek eyleme gider.
void _openChat(ProviderContainer container, ChatEntryOrigin origin) {
  openChatForLaunch(router, container: container, origin: origin);
}

/// LIFE-P1-04a — Android paylaşım menüsünden gelen metin/URL sohbet giriş
/// alanına taslak olarak düşer (yerel; ağ yok). Onaysız kayıt oluşmaz.
void _listenSharedCapture(ProviderContainer container) {
  try {
    unawaited(
      attachSharedCapture(
        MethodChannelSharedCaptureBridge(),
        container.read(sharedCaptureInboxProvider.notifier),
        onReceived: () => _openChat(container, ChatEntryOrigin.share),
      ),
    );
  } catch (_) {
    // Paylaşım köprüsü yoksa (iOS / test) sessizce atlanır.
  }
}

/// FK7 — widget / kısayol / hızlı ayar "anlat" bağlantısı
/// (`lifeos://capture?voice=1`): sohbet açılır, mikrofon başlar; kendiliğinden
/// kayıt yok.
void _listenQuickCapture(ProviderContainer container) {
  // L2-086: the one way into the chat asks the microphone itself.
  void handle(Uri? uri) => handleQuickCaptureLink(
    container,
    uri,
    openEntry: (request) => openChatForLaunch(
      router,
      container: container,
      origin: request.origin,
      voice: request.voice,
    ),
  );

  try {
    unawaited(
      HomeWidget.initiallyLaunchedFromHomeWidget().then(
        handle,
        onError: (_) {},
      ),
    );
    HomeWidget.widgetClicked.listen(handle, onError: (_) {});
  } catch (_) {
    // Eklenti yoksa (masaüstü, test) hızlı kayıt bağlantısı yok sayılır.
  }

  // L2-163: iPhone (AppDelegate bridge) and Android (MainActivity) take the
  // Tell link out before Flutter's own link handling, which would give it to
  // the router as a page and undo the chat; they hand it over on one channel.
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android)) {
    bindQuickCaptureChannel(handle);
  }
}
