import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/features/memory/smart_memory_service.dart';

/// Persistent app shell — Claude Design V2.
///
/// Used to host a dark glassmorphism bottom nav, but the Claude Design
/// migration moved navigation into each screen via `LifePageScaffold` +
/// `LifeMainTabs`. This shell just enforces the auth gate and triggers
/// the weekly-summary check on first frame.
class AppShell extends ConsumerStatefulWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SmartMemoryService.checkForWeeklySummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authUserProvider);
    final authService = ref.watch(authServiceProvider);
    final user = authState.value ?? authService.currentUser;

    if (kForceAuthOnStart && user == null) {
      return const AuthScreen(popOnSuccess: false);
    }

    return widget.child;
  }
}

// Keep enum for backward compat if referenced elsewhere
enum AppTab { home, today, journal, analytics, settings }
