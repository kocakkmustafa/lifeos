import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/integrity/db_open_guard.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/migrations/migration_runner.dart';
import 'package:lifeos/core/utils/startup_tracker.dart';
import 'package:lifeos/app/router.dart' as app_router;
import 'package:lifeos/features/system/recovery/recovery_screen.dart';

/// Wraps the app and runs DB bootstrap. Shows loading/migration or RecoveryScreen on failure.
class BootScreen extends ConsumerStatefulWidget {
  final Widget child;

  const BootScreen({super.key, required this.child});

  @override
  ConsumerState<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends ConsumerState<BootScreen> {
  DbBootStatus _status = DbBootStatus.idle;
  Object? _error;
  String _migrationMessage = 'Preparing...';
  bool _didRefreshRouter = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    StartupTracker.mark('T1.5: BootScreen initialization started');
    await SecureWipeService.checkAndResumeWipe();
    
    // Move Hive Init and Migration here to not block main()
    await HiveService.init();
    await MigrationRunner.run();
    StartupTracker.mark('T2.5: Hive & Migration done');
    
    await _tryBootstrap();
  }

  Future<void> _tryBootstrap() async {
    if (!mounted) return;
    setState(() {
      _status = DbBootStatus.loading;
      _error = null;
      _migrationMessage = 'Preparing...';
    });

    final db = ref.read(appDatabaseProvider);
    final status = await DbOpenGuard.open(db);
    
    if (status == DbBootStatus.success) {
      StartupTracker.mark('T3: DB open complete');
    }

    if (mounted) {
      setState(() {
        _status = status;
        if (status != DbBootStatus.success) {
          _error = DatabaseBootManager.lastError;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_status == DbBootStatus.success) {
      if (!_didRefreshRouter) {
        _didRefreshRouter = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          StartupTracker.mark('T5: first frame rendered');
          StartupTracker.report();
          // Re-evaluate router redirect now that Hive is initialized
          if (mounted) {
            app_router.router.refresh();
          }
        });
      }
      return widget.child;
    }

    if (_status == DbBootStatus.loading ||
        _status == DbBootStatus.idle ||
        _status == DbBootStatus.migrating) {
      final isMigrating = _status == DbBootStatus.migrating;
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: Colors.deepPurple),
              const SizedBox(height: 24),
              Text(
                isMigrating
                    ? 'Upgrading Database...'
                    : 'Securing Environment...',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (isMigrating) ...[
                const SizedBox(height: 12),
                Text(
                  _migrationMessage,
                  style: const TextStyle(color: Colors.white38, fontSize: 13),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Please do not close the app.',
                  style: TextStyle(
                    color: Colors.amber,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return RecoveryScreen(
      status: _status,
      error: _error,
      onRetry: _tryBootstrap,
    );
  }
}
