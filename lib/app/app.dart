import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

import '../core/services/auth_service.dart';
import '../core/services/app_refresh.dart';
import '../core/services/sync_service.dart';
import '../core/storage/hive_service.dart';
import '../core/services/theme_mode_provider.dart';
import '../core/services/scope_service.dart';
import '../features/debug/boot_screen.dart';
import 'router.dart';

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
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: 'LifeOS',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      themeMode: themeMode,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      builder: (context, child) => BootScreen(child: child ?? const SizedBox.shrink()),
    );
  }
}
