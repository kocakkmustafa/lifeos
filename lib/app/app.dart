import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/app/app_lock_gate.dart';
import 'package:lifeos/app/di/meaning_forget_follow.dart';
import 'package:lifeos/app/di/usage_counting_binding.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:async';

import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/features/auth/auth_failure_message.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/services/entitlement_sign_in_check.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/status_bar_style.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';
import 'package:lifeos/app/di/health_value_consent_binding.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/app/session_ended_notice.dart';

import 'package:lifeos/core/error/global_error_notifier.dart';
import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/features/system/presentation/safe_recovery_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/app_messenger.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

class LifeOSApp extends ConsumerStatefulWidget {
  const LifeOSApp({super.key});

  @override
  ConsumerState<LifeOSApp> createState() => _LifeOSAppState();
}

class _LifeOSAppState extends ConsumerState<LifeOSApp>
    with WidgetsBindingObserver {
  StreamSubscription<AuthUser?>? _authSub;
  StreamSubscription<void>? _recoverySub;
  late final VoidCallback _onDataChanged;
  late final HealthValueGate _healthConsent;
  final _authMessengerKey = GlobalKey<AppMessengerState>();
  AuthFailureKind? _pendingAuthFailure;
  String? _messagesFor;
  Object? _lastAuthError;
  bool _authFeedbackScheduled = false;
  final _sessionEnded = SessionEndedNotice(router);

  /// Geçiş eşzamanlı uygulandıysa [then] hemen, beklediyse uygulanınca koşar.
  static void _afterSwitch(FutureOr<void> switched, void Function() then) =>
      AccountSwitchBarrier.whenApplied(switched, then);

  void _handleAuthError(Object error, StackTrace _) {
    if (!mounted ||
        BackupLifecycle.isWiping ||
        identical(error, _lastAuthError)) {
      return;
    }
    setState(() {
      _lastAuthError = error;
      _pendingAuthFailure = classifyAuthFailure(error, recovery: true);
    });
    _scheduleAuthFeedback();
  }

  void _scheduleAuthFeedback() {
    if (_pendingAuthFailure == null || _authFeedbackScheduled) return;
    _authFeedbackScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _authFeedbackScheduled = false;
      if (!mounted || BackupLifecycle.isWiping) return;
      final messenger = _authMessengerKey.currentState;
      final context = _authMessengerKey.currentContext;
      final failure = _pendingAuthFailure;
      final loc = context == null ? null : AppLocalizations.of(context);
      if (messenger == null || loc == null || failure == null) return;
      if (failure == AuthFailureKind.sessionEnded) {
        if (!_sessionEnded.canShow) return; // Again when the router has a page.
        _pendingAuthFailure = null;
        _sessionEnded.show(messenger, loc);
        return;
      }
      _pendingAuthFailure = null;
      messenger.showSnackBar(
        stayingSnackBar(
          authFailureMessage(loc, failure),
          matter: Matter.signIn,
        ),
      );
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    router.routerDelegate.addListener(_scheduleAuthFeedback);
    _healthConsent = bindHealthValueConsent(
      ref.read,
      navigator: () => router.routerDelegate.navigatorKey.currentContext,
    );
    _onDataChanged = () {
      if (!mounted || BackupLifecycle.isWiping) return;
      ref.read(appRefreshProvider.notifier).bump();
    };
    SyncService.setOnDataChanged(_onDataChanged);
    HiveService.setOnDataChanged(_onDataChanged);
    final authService = ref.read(authServiceProvider);
    _messagesFor = authService.currentUser?.id;
    // YENİ-66a: açılışta süren silme yok → eşzamanlı uygulanır.
    _afterSwitch(
      AccountSwitchBarrier.switchTo(authService.currentUser?.id),
      () {},
    );
    // LIFEOS-P0-05: the legacy-entitlement adoption is deliberately NOT called
    // here. It was, and storage is not open yet at initState — BootScreen owns
    // HiveService.init() and is built in this widget's build(), afterwards. The
    // write threw into unawaited's error zone and every existing subscriber
    // silently lost the premium they had paid for. It runs in BootScreen now,
    // immediately after init(); this listener re-runs it on auth changes,
    // by which point storage is open.
    // YENİ-32: hesap değişiminde widget temizliği + yeni hesap güncellemesi.
    final container = ProviderScope.containerOf(context, listen: false);
    final widgetSync = WidgetAccountSync(
      () => container.read(homeWidgetServiceProvider),
      initialUserId: authService.currentUser?.id,
      databaseOpened: DatabaseBootManager.opened,
    );
    // L2-162: a summary of the account signed in before goes at start.
    unawaited(widgetSync.settleAtStart());
    // L2-181: after every sign-in the server's answer about the account's
    // purchases is read once before any price is offered.
    ref
        .read(entitlementSignInCheckProvider)
        .listen(
          authService.onAuthStateChange,
          initialUserId: authService.currentUser?.id,
        );
    _authSub = authService.onAuthStateChange.listen((user) {
      if (!mounted) return;
      // A message that stays does not stand over another account. Also while
      // the phone is erased, which can sign out.
      if (user?.id != _messagesFor) {
        _messagesFor = user?.id;
        _authMessengerKey.currentState?.dropStaying(
          signedOut: user == null,
          keep: _sessionEnded.bar,
        );
      }
      if (BackupLifecycle.isWiping) return;
      if (user != null) {
        if (_pendingAuthFailure == AuthFailureKind.sessionEnded) {
          _pendingAuthFailure = null;
        }
        _sessionEnded.close();
      }
      // YENİ-66a: süren kalıcı silme varsa geçiş onu bekler; kapsama bağlı
      // sonraki işler geçiş UYGULANINCA koşar (yoksa aynı karede, bugünkü gibi).
      _afterSwitch(AccountSwitchBarrier.switchTo(user?.id), () {
        if (!mounted || BackupLifecycle.isWiping) return;
        unawaited(PremiumService.adoptLegacyEntitlementForCurrentScope());
        final claimed =
            HiveService.adoptLegacyProfileAndStreakForCurrentScope();
        unawaited(claimed);
        unawaited(widgetSync.onUserChanged(user?.id, rowsClaimed: claimed));
        unawaited(const HiveProviderBindingLedger().readCurrentBinding());
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || BackupLifecycle.isWiping) return;
          ref.read(appRefreshProvider.notifier).bump();
        });
      });
    }, onError: _handleAuthError);
    // Şifre sıfırlama deep link'i (io.supabase.lifeos://reset-password):
    // Supabase PASSWORD_RECOVERY event'i geldiğinde kullanıcıyı yeni şifre
    // ekranına götür. Recovery linki geçici bir oturum açar; ekran
    // yakalanmış token ile yalnız bu recovery hesabının şifresini günceller.
    _recoverySub = authService.onPasswordRecovery.listen((_) {
      if (!mounted || BackupLifecycle.isWiping) return;
      _pendingAuthFailure = null;
      _lastAuthError = null;
      // The link's page starts clean: what stayed goes, and as before the
      // message shown now.
      _authMessengerKey.currentState
        ?..dropStaying(signedOut: false)
        ..hideCurrentSnackBar();
      router.go('/reset-password');
    }, onError: _handleAuthError);
    // IAP akışını boot'ta başlat: purchase-stream listener'ı paywall hiç
    // açılmadan da dinlesin — askıda kalan / out-of-band transaction'lar
    // (restore, Ask-to-Buy onayı, kesintiye uğrayan satın alma) kaçmasın.
    // Fire-and-forget: mağaza yoksa sessiz no-op, boot'u asla bloklamaz.
    unawaited(() async {
      try {
        // L2-024: mağaza bağlantısı da izin kayıtları okunduktan sonra.
        await StartNetworkGate.opened;
        if (!mounted) return;
        await ref.read(subscriptionServiceProvider).initialize();
      } catch (_) {
        // IAP başlatılamazsa boot devam eder — paywall açılınca tekrar dener.
      }
    }());
    // L2-141: an account deletion left by an earlier run is settled with the
    // server's answer (never guessed), after the network may be used.
    unawaited(() async {
      await StartNetworkGate.opened;
      if (!mounted) return;
      await ref.read(accountDeletionServiceProvider).resolvePendingDeletion();
    }());
  }

  @override
  void dispose() {
    if (identical(HealthValueConsent.gate, _healthConsent)) {
      HealthValueConsent.gate = null;
    }
    HiveService.removeOnDataChanged(_onDataChanged);
    SyncService.removeOnDataChanged(_onDataChanged);
    _authSub?.cancel();
    _recoverySub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    router.routerDelegate.removeListener(_scheduleAuthFeedback);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      SyncService.syncNow();
      unawaited(AppTempFiles.sweepShared());
      // v2 C3 (denetim 2026-07-29): reconcileFromServer 0 çağıranlıydı —
      // apple-asn-v2/google-rtdn webhook'ları iptal/iade yazsa bile istemci
      // ASLA okumuyordu; yerel yetki yalnız satın-alma anındaki önbellekti.
      // Fail-safe tasarımı gereği (belirsiz okumada düşürmez) her devam
      // edişte fırsatçı çağrılması güvenlidir.
      // Kapı kapalıyken atlanır; bekleyen istekler birikmesin.
      if (StartNetworkGate.isOpen) {
        unawaited(const PremiumService().reconcileFromServer());
        unawaited(
          ref.read(accountDeletionServiceProvider).resolvePendingDeletion(),
        );
      }
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    ref.read(localePreferencesProvider.notifier).refreshDeviceLocale();
  }

  @override
  Widget build(BuildContext context) {
    _scheduleAuthFeedback();
    // Sahip değişimi (c127c4d): hesap değişince Sentry yeni sahibin R3 kaydına
    // göre uyarlanır; kök izlediği için süre boyunca canlı kalır.
    ref.watch(crashOwnerSyncProvider);
    // L2-220a: counting of the first month; null while it is switched off.
    ref.watch(usageCountingProvider);
    // L2-190: deletions the outside meaning service still owes; null while
    // it is switched off.
    ref.watch(meaningForgetFollowProvider);
    final appearance = ref.watch(appearancePreferencesProvider);
    final locale = ref.watch(localePreferencesProvider).locale;
    return AppearanceScope(
      child: Builder(
        builder: (context) {
          return ValueListenableBuilder<bool>(
            valueListenable: GlobalErrorNotifier.isFatalError,
            builder: (context, isFatal, child) {
              if (isFatal) {
                return SafeRecoveryScreen(
                  themeMode: appearance.themeMode,
                  locale: locale,
                );
              }

              // Keep OS accessibility above MaterialApp's theme selection.
              // Theme changes preserve the existing router and provider container.
              return MaterialApp.router(
                title: 'LifeOS',
                locale: locale,
                localeListResolutionCallback: AppLocale.resolve,
                debugShowCheckedModeBanner: false,
                routerConfig: router,
                themeMode: appearance.themeMode,
                theme: buildAppTheme(),
                darkTheme: buildAppTheme(brightness: Brightness.dark),
                highContrastTheme: buildAppTheme(highContrast: true),
                highContrastDarkTheme: buildAppTheme(
                  brightness: Brightness.dark,
                  highContrast: true,
                ),
                themeAnimationDuration: AuroraSettings.still(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocale.supported,
                builder: (context, child) {
                  Intl.defaultLocale = Localizations.localeOf(
                    context,
                  ).toLanguageTag();
                  // L2-026: base status bar style for every screen; a top
                  // strip sets its own while it shows.
                  return AppMessenger(
                    key: _authMessengerKey,
                    child: StatusBarBase(
                      child: BootScreen(
                        child: AppLockGate(
                          child: child ?? const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
