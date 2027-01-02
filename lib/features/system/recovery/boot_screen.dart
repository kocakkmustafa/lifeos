import 'dart:async';

import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/integrity/db_open_guard.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/integrity/recovery_orchestrator.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/utils/completion_tracker.dart';
import 'package:lifeos/core/utils/startup_tracker.dart';
import 'package:lifeos/app/di/brain_store_opening.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/app/router.dart' as app_router;
import 'package:lifeos/app/di/health_read_port_binding.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/app/di/legacy_hold_erasure_binding.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/system/recovery/boot_preparation.dart';
import 'package:lifeos/features/system/recovery/recovery_screen.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/features/transfer/presentation/transfer_boot_screens.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';

/// Wraps the app and runs DB bootstrap. Shows loading/migration or RecoveryScreen on failure.
class BootScreen extends ConsumerStatefulWidget {
  final Widget child;

  const BootScreen({super.key, required this.child});

  static final CompletionTracker _boots = CompletionTracker();

  /// LIFE-254: sürmekte olan açılış işleri (ilk açılış, «Tekrar dene», taşıma
  /// sürdürme) bitince tamamlanır. Test, ekran yoklaması yerine işin kendisini
  /// bekler; üretim davranışı değişmez.
  @visibleForTesting
  static Future<void> get debugBootsSettled => _boots.settled;

  /// Bir açılış işi sürüyor mu (bkz. [debugBootsSettled]).
  @visibleForTesting
  static bool get debugBootBusy => _boots.isBusy;

  /// Şimdiye dek başlayan açılış işi sayısı (işin başladığını görmek için).
  @visibleForTesting
  static int get debugBootsStarted => _boots.startedCount;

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
  final int _deletionsAtStart = SecureWipeService.deletionsStarted;
  bool get _erasedHere =>
      SecureWipeService.deletionsStarted != _deletionsAtStart;

  /// Kalıcı olabilecek arızayla biten açılış sayısı, son iyi açılıştan beri
  /// (L2-013). Bu açılış bir kez sayılır.
  int? _stuckStarts;
  bool _faultPersists = false;

  bool _didRefreshRouter = false;

  /// Is the app's own screen, and with it the router, in the tree?
  bool _routerShown = false;

  /// LIFE-142 PR3: yarım kalmış taşıma geri yüklemesi kapısı. `proceed` dışında
  /// normal açılış YOKTUR.
  TransferGateOutcome _transferGate = TransferGateOutcome.proceed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    BootScreen._boots.track(_initializeApp());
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

  /// L2-118: the router listens for links only while it is in the tree. iOS
  /// hands over the link that starts the app after the first frame, often while
  /// this screen still opens the storage: the router keeps it until it appears.
  /// Every other address goes on as before.
  @override
  Future<bool> didPushRouteInformation(RouteInformation information) async {
    final uri = information.uri;
    if (_routerShown ||
        (!isMcpAuthorizeLink(uri) && authLinkRedirect(uri) == null)) {
      return false;
    }
    app_router.router.go(uri.toString());
    return true;
  }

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
        // LIFE-155: izin kayıtları Hive açıldıktan sonra okunur. Önbellek
        // yenilenir (erken okuma boş görmüş olabilir) ve sunucudaki rıza kaydı
        // yerel karardan geride kaldıysa eşitlenir (eşitse ağ çağrısı yok).
        // `ref` gerektirdiğinden BootPreparation içinde değil, geri çağrıdadır;
        // çağrıldığı yer eski sıradakiyle aynı (çökme raporu kapısından sonra,
        // görünüm/dil okumasından önce).
        onConsentReadable: () {
          ref.invalidate(consentSnapshotProvider);
          // YENİ-55: bayrak kararı ilk okumada verilir (yukarıdaki tazeleme);
          // bilgi durumu ondan sonra okunsun.
          ref.invalidate(pendingWithdrawalNoticeProvider);
          // Bayrak kapatma uyguluyorsa görüntü bir kez diske işlenir
          // (başarılıysa bayrak da temizlenir); yazılamazsa kapatma bellekte
          // sürer.
          unawaited(SecureSettingsConsentStore.persistBootClosure());
          unawaited(ref.read(consentServiceProvider).retryPending());
          // LIFE-232: önceki oturumda tamamlanamayan hesap rıza silmeleri
          // yeniden denenir (depo artık açık; kuyruk yalnız hesap özeti taşır).
          unawaited(ref.read(consentServiceProvider).retryPendingPurges());
        },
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
    if (ref.read(appDatabaseProvider.exists)) {
      final stale = ref.read(appDatabaseProvider);
      ref.invalidate(appDatabaseProvider);
      try {
        await stale.close();
      } catch (e) {
        await _showFailure(DbBootStatus.failedUnknown, e);
        return;
      }
      // Gone while closing: nobody is left to open a database for.
      if (!mounted) return;
    }

    final db = ref.read(appDatabaseProvider);
    // L2-045: an erasure that goes on before the gate is up (a cut one, an
    // account's) reaches the copy of the old store too. Reads nothing yet.
    bindLegacyHoldErasure(db);
    final status = await DbOpenGuard.open(db);

    if (status == DbBootStatus.success) {
      StartupTracker.mark('T3: DB open complete');
      unawaited(FailureJournal.clearStuckStarts());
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
      // YENİ-66c: yarım kalmış kayıt silmeleri ilk ekrandan ve kapıdan önce
      // tamamlanır (fırlatmaz, bekleme sınırlı).
      if (mounted) await ref.read(captureEraseRecoveryProvider).start();
      // L2-156: the gate's recovery and an import need the brain's store.
      if (mounted) {
        bindBrainStoreOpening(
          ProviderScope.containerOf(context, listen: false),
        );
      }
      // LIFE-099c2b1: Hive + Drift açık; kapı saklama + Recovery'si ARKA
      // PLANDA koşar (açılışı beklemez/düşürmez; hata içeride yakalanır).
      unawaited(startWriteGateRuntime(db));
      // L2-154: behind the strip's switch. The app's container reads the
      // consent at every later call; this screen's ref ends with the screen.
      if (mounted) {
        startHealthReadPort(
          ProviderScope.containerOf(context, listen: false).read,
        );
      }
      // L2-045: eski kutuların korunan alana kopyası; anahtar kapalıyken boş.
      // Olay kuyruğuna bırakılır: ilk ekranı beklemez, hatası açılışı düşürmez.
      // L2-226: the screen can leave the tree while a step above is awaited,
      // and `ref` ends with it. The copy below is taken up at the next start.
      if (!mounted) return;
      final brain = ref.read(brainPersistenceOwnerProvider);
      // L2-093: then the handover of the signed-in owner; switched off
      // (LIFEOS_LEGACY_HANDOVER) it reads and writes nothing.
      unawaited(
        Future<void>(() async {
          await startLegacyCopyRuntime(db, brain: () => brain);
          await startLegacyHandoverRuntime(db, brain: () => brain);
        }),
      );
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
    // Kalıcı olabilecek arıza: ancak üç ayrı açılışta görüldüyse VE bu açılışta
    // «Tekrar dene» de çözmediyse kalıcı sayılır (sayaç okunamazsa sayılmaz).
    var persists = false;
    if (RecoveryOrchestrator.mayBePermanent(error)) {
      final starts = _stuckStarts ??= await FailureJournal.recordStuckStart();
      persists = starts >= 3 && _retryBusy;
    }
    if (!mounted) return;
    setState(() {
      _status = status;
      _error = error;
      _resetPending = resetPending;
      _faultPersists = persists;
    });
  }

  bool _retryBusy = false;

  /// Kurtarma ekranındaki «Tekrar dene» ve «Yerel veriyi sıfırla»dan sonraki
  /// yeniden deneme (LIFE-229 A). Her durumda TAM açılışı (`BootPreparation.run`
  /// → veri tabanı açılışı) koşar. Eskiden veri tabanı hatalarında yalnız
  /// `_tryBootstrap` koşuyordu: sıfırlamadan sonra Hive yeniden başlamaz,
  /// taşıma kapısı değerlendirilmez, kullanıcı «Yedeğim var»a kapat-aç yapmadan
  /// ulaşamazdı. Tam açılış her adımda tekrarlanabilir (`HiveService.init`
  /// zaten açıksa döner; göç, çökme raporu kapısı ve ayar adımları idempotent).
  /// Çift dokunuş iki açılış koşturmaz.
  Future<void> _retryFullBoot() async {
    if (_retryBusy) return;
    _retryBusy = true;
    try {
      if (!mounted) return;
      // Kurtarma ekranı yerine yükleme ekranı: hazırlık sürerken ikinci bir
      // dokunuş mümkün olmaz; hata olursa `_initializeApp` hata durumunu yazar.
      setState(() {
        _status = DbBootStatus.loading;
        _error = null;
      });
      // Taze `appDatabaseProvider` örneği `_tryBootstrap` içinde kurulur (#400
      // ile aynı yerleşim; `_initializeApp` sonunda oraya varır).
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
    _routerShown = false;
    if (_transferGate == TransferGateOutcome.restartRequired) {
      return const TransferRestartScreen();
    }
    if (_transferGate == TransferGateOutcome.failed) {
      return TransferResumeFailedScreen(
        onRetry: () => BootScreen._boots.track(_retryTransferGate()),
        onAbandon: () => BootScreen._boots.track(_abandonTransferAndContinue()),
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
      _routerShown = true;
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
              faultPersists: _faultPersists,
              onRetry: () => BootScreen._boots.track(_retryFullBoot()),
            ),
          ),
        ],
      ),
    );
  }
}
