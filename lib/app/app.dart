import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/error/global_error_notifier.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/services/theme_mode_provider.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/router.dart';
import 'package:lifeos/ui/theme/app_theme.dart';

/// Application root. Wires up:
/// - GoRouter (from `lib/ui/router.dart`)
/// - Light + dark Material theme (from `lib/ui/theme/app_theme.dart`)
/// - Auth/sync data-change observers
/// - Fatal-error recovery surface (inline; boot screen removed in V2)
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
          return MaterialApp(
            home: const _FatalRecovery(),
            theme: AppTheme.light(),
            debugShowCheckedModeBanner: false,
          );
        }

        final themeMode = ref.watch(themeModeProvider);

        return MaterialApp.router(
          title: 'LifeOS',
          debugShowCheckedModeBanner: false,
          routerConfig: appRouter,
          themeMode: themeMode,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
        );
      },
    );
  }
}

/// Tiny inline recovery surface — replaces the old `SafeRecoveryScreen` so
/// removing `lib/features/system/recovery` doesn't leave dangling imports.
class _FatalRecovery extends StatelessWidget {
  const _FatalRecovery();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline, size: 32),
              const SizedBox(height: 16),
              Text('Bir şey ters gitti.',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text(
                'Veriler cihazda güvende. Uygulamayı yeniden açtığında '
                'çalışmaya devam ederiz.',
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () =>
                    GlobalErrorNotifier.isFatalError.value = false,
                child: const Text('Yeniden dene'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
