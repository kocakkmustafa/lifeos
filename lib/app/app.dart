import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/app/router.dart';

import 'package:lifeos/core/error/global_error_notifier.dart';
import 'package:lifeos/features/system/presentation/safe_recovery_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class LifeOSApp extends ConsumerStatefulWidget {
  const LifeOSApp({super.key});

  @override
  ConsumerState<LifeOSApp> createState() => _LifeOSAppState();
}

class _LifeOSAppState extends ConsumerState<LifeOSApp>
    with WidgetsBindingObserver {
  StreamSubscription<AuthUser?>? _authSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SyncService.setOnDataChanged(
      () => ref.read(appRefreshProvider.notifier).bump(),
    );
    HiveService.setOnDataChanged(
      () => ref.read(appRefreshProvider.notifier).bump(),
    );
    final authService = ref.read(authServiceProvider);
    ScopeService.setCurrentUserId(authService.currentUser?.id);
    _authSub = authService.onAuthStateChange.listen((user) {
      ScopeService.setCurrentUserId(user?.id);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(appRefreshProvider.notifier).bump();
      });
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      SyncService.syncNow();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: GlobalErrorNotifier.isFatalError,
      builder: (context, isFatal, child) {
        if (isFatal) {
          return const SafeRecoveryScreen();
        }

        // Claude Design V2 is light-only (warm paper). User-selected
        // theme mode is ignored at the MaterialApp level so the entire
        // app always renders the warm-paper Claude surface.
        return MaterialApp.router(
          title: 'LifeOS',
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          themeMode: ThemeMode.light,
          theme: GlassTheme.lightTheme,
          darkTheme: GlassTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) =>
              BootScreen(child: child ?? const SizedBox.shrink()),
        );
      },
    );
  }
}
