import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/app.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/services/app_health_logger.dart';
import 'package:lifeos/core/services/sentry_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/services/performance_logger.dart';
import 'package:lifeos/core/error/error_handler.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/utils/startup_tracker.dart';
import 'package:lifeos/app/di/health_integration_providers.dart';

final kAppLaunchTime = DateTime.now();

Future<void> main() async {
  StartupTracker.start(); // T0

  AppHealthLogger? logger;
  var isLogging = false;

  void safeLog(
      String tag, String message, Object error, StackTrace? stackTrace) {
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
    safeLog('flutter', 'unhandled flutter error', details.exception, details.stack);
    unawaited(SentryService.capture(details.exception,
        stackTrace: details.stack, hint: 'flutter'));
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    ErrorHandler.handle(error, stack);
    safeLog('platform', 'unhandled platform error', error, stack);
    unawaited(SentryService.capture(error, stackTrace: stack, hint: 'platform'));
    return true;
  };

  await SentryService.init(() => runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    StartupTracker.mark('T1: Binding initialized');

    // ── Init local storage ──
    // V2 removed BootScreen, so Hive must be opened before runApp. The
    // call is awaited because every screen reads from encrypted boxes
    // (today state, mood, finance tx, settings) on first paint.
    try {
      await HiveService.init();
      StartupTracker.mark('T1.5: Hive initialized');
    } catch (e, st) {
      ErrorHandler.handle(e, st);
      safeLog('hive', 'init failed', e, st);
    }

    // ── Init Supabase (deferred to prevent blocking cold start) ──
    unawaited(Future(() async {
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
    }));

    // ── Build provider tree and run app ──
    final container = ProviderContainer(
      overrides: healthIntegrationOverrides,
    );
    StartupTracker.mark('T2: Composition root ready');
    
    logger = container.read(appHealthLoggerProvider);

    final initDuration =
        DateTime.now().difference(kAppLaunchTime).inMilliseconds;
    container
        .read(performanceLoggerProvider.notifier)
        .logDuration('Cold Start (runApp)', initDuration);

    StartupTracker.mark('T4: runApp called');
    runApp(UncontrolledProviderScope(
      container: container,
      child: const LifeOSApp(),
    ));
  }, (error, stackTrace) {
    ErrorHandler.handle(error, stackTrace);
    safeLog('zone', 'unhandled async error', error, stackTrace);
    unawaited(SentryService.capture(error, stackTrace: stackTrace, hint: 'zone'));
  }));
}
