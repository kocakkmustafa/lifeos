import 'dart:async';

import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';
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
import 'package:lifeos/features/settings/appearance_preferences.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/crash_reporting_gate.dart';
import 'package:lifeos/features/transfer/presentation/transfer_boot_screens.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';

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
  bool _didRefreshRouter = false;

  /// LIFE-142 PR3: yarım kalmış taşıma geri yüklemesi kapısı. `proceed` dışında
  /// normal açılış YOKTUR.
  TransferGateOutcome _transferGate = TransferGateOutcome.proceed;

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
      // LIFE-142 PR3: yarım kalmış bir taşıma geri yüklemesi, HİÇBİR veri
      // açılmadan önce sürdürülür; başarısızsa normal açılış yapılmaz.
      final gate = await ref.read(transferBootGateProvider)();
      if (gate != TransferGateOutcome.proceed) {
        if (!mounted) return;
        setState(() => _transferGate = gate);
        return;
      }
      if (_transferGate != TransferGateOutcome.proceed && mounted) {
        setState(() => _transferGate = TransferGateOutcome.proceed);
      }
      await SecureWipeService.checkAndResumeWipe();

      // Move Hive Init and Migration here to not block main()
      await HiveService.init();
      // Older releases kept the resume marker only in encrypted Hive. It was
      // invisible to the cold check above; adopt it before migrations/UI read
      // private data, then reopen the stores removed by the recovery.
      if (await SecureWipeService.checkAndResumeWipe()) {
        await HiveService.init();
      }
      await MigrationRunner.run();
      // Owner rule 2026-10-23: crash reporting (incl. native handlers)
      // starts only now, when the stored consent can be read.
      unawaited(CrashReportingRuntime.apply(crashReportingAllowed()));
      if (!mounted) return;
      // LIFE-155: izin kayıtları Hive açıldıktan sonra okunur. Önbellek
      // yenilenir (erken okuma boş görmüş olabilir) ve sunucudaki rıza kaydı
      // yerel karardan geride kaldıysa eşitlenir (eşitse ağ çağrısı yok).
      ref.invalidate(consentSnapshotProvider);
      unawaited(ref.read(consentServiceProvider).retryPending());
      if (!ref
          .read(appearancePreferencesProvider.notifier)
          .hydrateFromStorage()) {
        throw StateError('Appearance preferences could not be loaded.');
      }
      if (!ref.read(localePreferencesProvider.notifier).hydrateFromStorage()) {
        throw StateError('Locale preferences could not be loaded.');
      }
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
      // Bulut eşzamanlama bu sürümde yok: eski sürümlerden kalan açık
      // tercih sıfırlanır (gizlilik politikasıyla uyum, kCloudSyncAvailable).
      try {
        await SyncService.dropUnavailableSyncPreference();
      } catch (e) {
        debugPrint('BootScreen: sync preference reset failed: $e');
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

  bool _transferBusy = false;

  /// Çift dokunuş aynı anda iki sürdürme koşturmasın.
  Future<void> _retryTransferGate() async {
    if (_transferBusy) return;
    _transferBusy = true;
    try {
      await _initializeApp();
    } finally {
      _transferBusy = false;
    }
  }

  Future<void> _abandonTransferAndContinue() async {
    if (_transferBusy) return;
    _transferBusy = true;
    try {
      try {
        await TransferBootGate.abandon();
      } catch (_) {
        // Bırakılamadıysa kapı yeniden denemede yine durur; veri silinmez.
      }
      if (!mounted) return;
      // Bayrak, sürdürme (kapı + açılış) bitene kadar tutulur.
      await _initializeApp();
    } finally {
      _transferBusy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_transferGate == TransferGateOutcome.restartRequired) {
      return const TransferRestartScreen();
    }
    if (_transferGate == TransferGateOutcome.failed) {
      return TransferResumeFailedScreen(
        onRetry: _retryTransferGate,
        onAbandon: _abandonTransferAndContinue,
      );
    }
    if (_status == DbBootStatus.success) {
      if (!_didRefreshRouter) {
        _didRefreshRouter = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          // A post-frame callback after DB success, before router refresh.
          // It is not the first presented application frame or useful-task time.
          StartupTracker.mark('T5: DB-ready post-frame callback');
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
        backgroundColor: LifePalette.of(
          context,
        ).bgPrimary, // LifeTokens.bgPrimary
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LifeOS',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w500,
                    color: LifePalette.of(context).inkPrimary, // inkPrimary
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.only(left: 14),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: LifePalette.of(context).accent,
                        width: 2,
                      ), // accent
                    ),
                  ),
                  child: Text(
                    isMigrating
                        ? l10n.nightBootMigrationHint
                        : l10n.nightBootPreparing,
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                      color: LifePalette.of(
                        context,
                      ).inkSecondary, // inkSecondary
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          LifePalette.of(context).accent, // accent terracotta
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isMigrating
                            ? l10n.nightBootMigrating
                            : l10n.nightBootSecurity,
                        style: TextStyle(
                          fontSize: 13,
                          color: LifePalette.of(
                            context,
                          ).inkTertiary, // inkTertiary
                        ),
                      ),
                    ),
                  ],
                ),
                if (isMigrating) ...[
                  const SizedBox(height: 18),
                  Text(
                    l10n.nightBootMigrating,
                    style: TextStyle(
                      fontSize: 12,
                      color: LifePalette.of(context).inkTertiary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.nightBootKeepOpen,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: LifePalette.of(context).warning, // warning amber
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
      onRetry: _status == DbBootStatus.failedStorageInit
          ? _initializeApp
          : _tryBootstrap,
    );
  }
}
