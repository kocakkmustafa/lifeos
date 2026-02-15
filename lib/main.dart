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
    debugPrint('[MAIN] Step 1: HiveService.init()');
    await HiveService.init();
    debugPrint('[MAIN] Step 2: MigrationRunner.run()');
    await MigrationRunner.run();
    debugPrint('[MAIN] Step 3: MigrationRunner done');
    if (!kE2E) {
      debugPrint('[MAIN] Step 4: Supabase.initialize()');
      await Supabase.initialize(
        url: 'https://hidivnqmuhqjehmozbks.supabase.co',
        anonKey: 'sb_publishable_0nhUeVpOHIuNWjFVK3q23w_3nQxIEXR',
      );
      debugPrint('[MAIN] Step 5: Supabase initialized');
      final supabase = Supabase.instance.client;
      if (kDebugMode) {
        debugPrint('Supabase REST URL: ${supabase.rest.url}');
      }
      try {
        debugPrint('[MAIN] Step 6: SyncService.startBackground()');
        await SyncService.startBackground();
        debugPrint('[MAIN] Step 7: SyncService started');
      } catch (e) {
        debugPrint('SyncService failed to start (Offline): $e');
      }
    }

    debugPrint('[MAIN] Step 8: Creating ProviderContainer');
    final container = ProviderContainer();
    logger = container.read(appHealthLoggerProvider);

    FlutterError.onError = (details) {
      if (kDebugMode) {
        FlutterError.presentError(details);
      }
      final error = details.exception;
      safeLog('flutter', 'unhandled flutter error', error, details.stack);
    };


    debugPrint('[MAIN] Step 9: runApp()');
    runApp(UncontrolledProviderScope(
      container: container,
      child: const LifeOSApp(),
    ));
    debugPrint('[MAIN] Step 10: runApp() called');
  }, (error, stackTrace) {
    debugPrint('[MAIN] ZONE ERROR: $error');
    debugPrint(stackTrace.toString());
    safeLog('zone', 'unhandled async error', error, stackTrace);
  });
}
