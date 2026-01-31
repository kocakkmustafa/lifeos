import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/config/runtime_flags.dart';
import 'core/migrations/migration_runner.dart';
import 'core/storage/hive_service.dart';
import 'core/services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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

  runApp(const ProviderScope(child: LifeOSApp()));
}
