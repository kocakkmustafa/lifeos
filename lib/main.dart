import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/config/runtime_flags.dart';
import 'core/migrations/migration_runner.dart';
import 'core/services/app_health_logger.dart';
import 'core/storage/hive_service.dart';
import 'core/services/sync_service.dart';

Future<void> main() async {
  AppHealthLogger? logger;
  var isLogging = false;

  void safeLog(String tag, String message, Object error, StackTrace? stackTrace) {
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

  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // ── Init local storage ──
    await HiveService.init();
    await MigrationRunner.run();

    // ── Init Supabase (non-blocking, fails gracefully offline) ──
    if (!kE2E) {
      try {
        await Supabase.initialize(
          url: 'https://hidivnqmuhqjehmozbks.supabase.co',
          anonKey: 'sb_publishable_0nhUeVpOHIuNWjFVK3q23w_3nQxIEXR',
        );
        try {
          await SyncService.startBackground();
        } catch (_) {
          // Offline — sync will retry later
        }
      } catch (_) {
        // Supabase init failed — app works fully offline
      }
    }

    // ── Build provider tree and run app ──
    final container = ProviderContainer();
    logger = container.read(appHealthLoggerProvider);

    FlutterError.onError = (details) {
      if (kDebugMode) {
        FlutterError.presentError(details);
      }
      final error = details.exception;
      safeLog('flutter', 'unhandled flutter error', error, details.stack);
    };

    runApp(UncontrolledProviderScope(
      container: container,
      child: const LifeOSApp(),
    ));
  }, (error, stackTrace) {
    if (kDebugMode) {
      debugPrint('[MAIN] ZONE ERROR: $error');
      debugPrint(stackTrace.toString());
    }
    safeLog('zone', 'unhandled async error', error, stackTrace);
  });
}
