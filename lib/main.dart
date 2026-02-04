import 'dart:async';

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
  WidgetsFlutterBinding.ensureInitialized();
  AppHealthLogger? logger;
  var isLogging = false;

  void safeLog(String tag, String message, Object error, StackTrace? stackTrace) {
    if (isLogging) return;
    isLogging = true;
    try {
      logger?.logError(tag, message, error, stackTrace);
    } catch (logError, logStackTrace) {
      debugPrint('Failed to log error: $logError');
      debugPrint(logStackTrace.toString());
    } finally {
      isLogging = false;
    }
  }

  await runZonedGuarded(() async {
    await HiveService.init();
    await MigrationRunner.run();
    if (!kE2E) {
      await Supabase.initialize(
        url: 'https://hidivnqmuhqjehmozbks.supabase.co',
        anonKey: 'sb_publishable_0nhUeVpOHIuNWjFVK3q23w_3nQxIEXR',
      );
      final supabase = Supabase.instance.client;
      debugPrint('Supabase REST URL: ${supabase.rest.url}');
      await SyncService.startBackground();
    }

    final container = ProviderContainer();
    logger = container.read(appHealthLoggerProvider);

    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      final error = details.exception;
      safeLog('flutter', 'unhandled flutter error', error, details.stack);
    };

    runApp(UncontrolledProviderScope(
      container: container,
      child: const LifeOSApp(),
    ));
  }, (error, stackTrace) {
    safeLog('zone', 'unhandled async error', error, stackTrace);
  });
}
