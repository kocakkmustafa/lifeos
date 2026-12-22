import 'dart:async';

import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/integrity/db_open_guard.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/utils/startup_tracker.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/app/router.dart' as app_router;
import 'package:lifeos/features/system/recovery/boot_preparation.dart';
import 'package:lifeos/features/system/recovery/recovery_screen.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';
import 'package:lifeos/features/transfer/presentation/transfer_boot_screens.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';

/// Wraps the app and runs DB bootstrap. Shows loading/migration or RecoveryScreen on failure.
class BootScreen extends ConsumerStatefulWidget {
  final Widget child;

  const BootScreen({super.key, required this.child});

  @override
  ConsumerState<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends ConsumerState<BootScreen>
    with WidgetsBindingObserver {
  final _recoveryNavigator = GlobalKey<NavigatorState>();

  DbBootStatus _status = DbBootStatus.idle;
  Object? _error;
  bool? _resetPending = false;

  /// Bu açılışta silme çalıştı mı (kurtarma ekranından ya da yarım kalmış bir
  /// sıfırlama soğuk açılışta sürdürülerek).
  final int _erasureAtStart = BackupLifecycle.erasureRevision;
  bool get _erasedHere => BackupLifecycle.erasureRevision != _erasureAtStart;

  bool _didRefreshRouter = false;

  /// LIFE-142 PR3: yarım kalmış taşıma geri yüklemesi kapısı. `proceed` dışında
  /// normal açılış YOKTUR.
  TransferGateOutcome _transferGate = TransferGateOutcome.proceed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeApp();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Sistem geri tuşu: yönlendirici henüz ağaçta olmadığından açık onay
  /// penceresini burası kapatır (vazgeçme sayılır). Pencere yoksa ya da ekran
  /// kurtarma ekranı değilse karışılmaz.
  @override
  Future<bool> didPopRoute() async =>
      await _recoveryNavigator.currentState?.maybePop() ?? false;

  Future<void> _initializeApp() async {
    StartupTracker.mark('T1.5: BootScreen initialization started');
    // v2 L-098 (denetim 2026-07-29): bu metot try/catch'SİZ çağrılıyordu.
    // `HiveService.init()` fırlatınca (kilit dosyası dışındaki HER hata
    // rethrow edilir) hata hiçbir yerde yakalanmıyor, `_status` `idle`da
    // kalıyor ve ekran SONSUZA DEK yükleme spinner'ında donuyordu — Drift
    // tarafında aynı senaryo için RecoveryScreen varken Hive tarafında yoktu.
    try {
      // Adım dizisi `BootPreparation.run` içindedir (LIFE-226: açılış testi de
      // aynı işlevi çağırır). Burada yalnız ekran durumu kalır.
      final result = await BootPreparation.run(
        transferGate: ref.read(transferBootGateProvider),
        onTransferGateProceed: () {
          if (_transferGate != TransferGateOutcome.proceed && mounted) {
            setState(() => _transferGate = TransferGateOutcome.proceed);
          }
        },
        isMounted: () => mounted,
        hydrateAppearance: () => ref
            .read(appearancePreferencesProvider.notifier)
            .hydrateFromStorage(),
        hydrateLocale: () =>
            ref.read(localePreferencesProvider.notifier).hydrateFromStorage(),
      );
      switch (result.status) {
        case BootPreparationStatus.transferGateStopped:
          if (!mounted) return;
          setState(() => _transferGate = result.gate);
          return;
        case BootPreparationStatus.unmounted:
          return;
        case BootPreparationStatus.completed:
          break;
      }
    } catch (e) {
      await _showFailure(DbBootStatus.failedStorageInit, e);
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

    // `appDatabaseProvider` önceki (başarısız) açılışı ÖNBELLEKTE tutar: eski
    // örnek yeniden denemede aynı hatayı verir. Taze örnek için sağlayıcı
    // yenilenir, eski örnek beklenerek kapatılır (LIFE-229A).
    if (ref.exists(appDatabaseProvider)) {
      final stale = ref.read(appDatabaseProvider);
      ref.invalidate(appDatabaseProvider);
      try {
        await stale.close();
      } catch (e) {
        await _showFailure(DbBootStatus.failedUnknown, e);
        return;
      }
    }

    final db = ref.read(appDatabaseProvider);
    final status = await DbOpenGuard.open(db);

    if (status == DbBootStatus.success) {
      StartupTracker.mark('T3: DB open complete');
      if ((_retryBusy || _erasedHere) && mounted) {
        try {
          await ref.read(privateDataErasureProvider).retryBrainPersistence();
        } catch (e) {
          // Beyin deposu açılışı engellemez; bellek içi kalır.
          debugPrint('BootScreen: brain reopen failed: ${e.runtimeType}');
        }
        // Silme mağaza dinleyicisini de kapatır; açıksa bu çağrı boştur.
        if (mounted) {
          unawaited(
            ref
                .read(subscriptionServiceProvider)
                .initialize()
                .catchError((Object _) {}),
          );
        }
      }
    }

    // L2-021: yarım kalmış bir hesap silme, ekran o hesabın kaydını okumadan
    // önce tamamlanır. Hata atmaz; bitmezse sonraki açılış yeniden dener.
    if (status == DbBootStatus.success && mounted) {
      await ref.read(accountDeletionServiceProvider).resumeInterruptedPurge();
    }

    if (status != DbBootStatus.success) {
      await _showFailure(status, DatabaseBootManager.lastError);
    } else if (mounted) {
      setState(() => _status = status);
    }
  }

  /// Yarım kalmış bir sıfırlama varsa ekran bunu söyler ve geri yükleme
  /// önermez: sonraki açılış geri yüklenen veriyi silerdi (L2-013-R1).
  Future<void> _showFailure(DbBootStatus status, Object? error) async {
    final resetPending = await SecureWipeService.isResetPending();
    if (!mounted) return;
    setState(() {
      _status = status;
      _error = error;
      _resetPending = resetPending;
    });
  }

  bool _retryBusy = false;

  /// Kurtarma ekranındaki «Tekrar dene» ve sıfırlamadan sonraki yeniden deneme
  /// (L2-013-R1; main'de #398). Her durumda TAM açılış koşar: silme Hive'ı da
  /// kapatır, yarım kalmış silme ancak `BootPreparation.run` içinde sürdürülür.
  /// Çift dokunuş iki açılış koşturmaz.
  Future<void> _retryFullBoot() async {
    if (_retryBusy || !mounted) return;
    _retryBusy = true;
    try {
      setState(() {
        _status = DbBootStatus.loading;
        _error = null;
      });
      await _initializeApp();
    } finally {
      _retryBusy = false;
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

    // L2-013-R1: `LifeOSApp` bu ekranı `MaterialApp.router(builder:)` içinde,
    // uygulamanın Navigator'ının ÜSTÜNDE kurar. Sıfırlama onayları (`showDialog`)
    // ve metin alanı menüleri bir Navigator/Overlay ister; burada yalnız kurtarma
    // ekranına ait olanı verilir. `none`: uygulamanın Hero denetleyicisi buna
    // bağlanmaz. Sayfa her çizimde güncellenir, ekranın durumu korunur.
    return HeroControllerScope.none(
      child: Navigator(
        key: _recoveryNavigator,
        onDidRemovePage: (_) {},
        pages: [
          MaterialPage<void>(
            child: RecoveryScreen(
              status: _status,
              error: _error,
              resetPending: _resetPending,
              dataErased: _erasedHere,
              onRetry: _retryFullBoot,
            ),
          ),
        ],
      ),
    );
  }
}
