import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/migrations/migration_runner.dart';
import 'core/storage/hive_service.dart';
import 'core/services/supabase_service.dart';
import 'core/services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  await MigrationRunner.run();
  await SupabaseService.initialize();
  await SyncService.startBackground();

  runApp(const ProviderScope(child: LifeOSApp()));
}
