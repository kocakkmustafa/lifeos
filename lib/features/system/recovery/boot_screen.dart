import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/premium_service.dart';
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
    // v2 L-098 (denetim 2026-07-29): bu metot try/catch'SİZ çağrılıyordu.
    // `HiveService.init()` fırlatınca (kilit dosyası dışındaki HER hata
    // rethrow edilir) hata hiçbir yerde yakalanmıyor, `_status` `idle`da
    // kalıyor ve ekran SONSUZA DEK yükleme spinner'ında donuyordu — Drift
    // tarafında aynı senaryo için RecoveryScreen varken Hive tarafında yoktu.
    try {
      await SecureWipeService.checkAndResumeWipe();

      // Move Hive Init and Migration here to not block main()
      await HiveService.init();
      await MigrationRunner.run();
      // LIFEOS-P0-05: move a pre-scoping entitlement into the account scope.
      // HERE, not in LifeOSApp.initState, because this is the first point at
      // which the Hive boxes it reads and writes are actually open. The scope
      // was already set from the restored session in initState, so an
      // upgrading subscriber adopts their own entitlement; if Supabase was not
      // ready yet the record lands on 'guest' provisionally and the first real
      // account to sign in claims it.
      // Guarded on its own. This is the boot critical path: an exception here
      // lands in the outer catch, flips the screen to failedStorageInit and
      // the app never starts. _wipeAppMetaForCurrentScope type-guards this
      // exact hazard with a comment saying why ("nothing writes one today,
      // which is exactly why an unguarded cast here is the kind of thing that
      // only fails in the field") — a corrupt app_meta scopes slice must cost
      // an unadopted entitlement, recoverable on the next auth change, not a
      // bricked launch.
      try {
        await PremiumService.adoptLegacyEntitlementForCurrentScope();
      } catch (e) {
        debugPrint('BootScreen: legacy entitlement adoption failed: $e');
      }
      StartupTracker.mark('T2.5: Hive & Migration done');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = DbBootStatus.failedStorageInit;
        _error = e;
      });
      return;
    }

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
        backgroundColor: const Color(0xFFFAF9F6), // LifeTokens.bgPrimary
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'LifeOS',
                  style: TextStyle(
                    fontFamily: 'Fraunces',
                    fontSize: 32,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1F1E1B), // inkPrimary
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.only(left: 14),
                  decoration: const BoxDecoration(
                    border: Border(
                      left: BorderSide(
                          color: Color(0xFFC86B3C), width: 2), // accent
                    ),
                  ),
                  child: Text(
                    isMigrating
                        ? '"Veritabanı güncelleniyor. Birkaç saniye sürebilir."'
                        : '"Defteri hazırlıyorum…"',
                    style: const TextStyle(
                      fontFamily: 'Fraunces',
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                      color: Color(0xFF5C5A53), // inkSecondary
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFFC86B3C), // accent terracotta
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isMigrating
                          ? 'Veritabanı yükseltiliyor…'
                          : 'Güvenlik hazırlığı…',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: Color(0xFF8A887F), // inkTertiary
                      ),
                    ),
                  ],
                ),
                if (isMigrating) ...[
                  const SizedBox(height: 18),
                  Text(
                    _migrationMessage,
                    style: const TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 12,
                      color: Color(0xFF8A887F),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Lütfen uygulamayı kapatma.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFB88A3E), // warning amber
                    ),
                  ),
                ],
              ],
            ),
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
