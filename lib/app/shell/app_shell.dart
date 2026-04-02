import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/features/memory/smart_memory_service.dart';
import 'package:lifeos/shared/widgets/glass_bottom_nav.dart';
import 'package:lifeos/shared/widgets/ai_floating_button.dart';

/// Persistent app shell with a dark glassmorphism bottom navigation bar.
/// Visible on ALL screens via GoRouter ShellRoute.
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

  int _currentIndex(String location) {
    if (location.startsWith('/today')) return 1;
    if (location.startsWith('/journal')) return 2;
    if (location.startsWith('/life/insights')) return 3;
    if (location.startsWith('/settings')) return 4;
    return 0; // home and everything else
  }

  void _onTabTap(int index) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/today');
        break;
      case 2:
        context.go('/journal');
        break;
      case 3:
        context.go('/life/insights');
        break;
      case 4:
        context.go('/settings');
        break;
    }
  }

  final _navItems = const [
    GlassNavItem(icon: Icons.home_rounded, label: 'Home'),
    GlassNavItem(icon: Icons.today_rounded, label: 'Today'),
    GlassNavItem(icon: Icons.auto_awesome, label: 'Journal'),
    GlassNavItem(icon: Icons.insights_rounded, label: 'Analytics'),
    GlassNavItem(icon: Icons.settings_rounded, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authUserProvider);
    final authService = ref.watch(authServiceProvider);
    final user = authState.value ?? authService.currentUser;

    if (kForceAuthOnStart && user == null) {
      return const AuthScreen(popOnSuccess: false);
    }

    final location = GoRouterState.of(context).uri.path;
    final currentIndex = _currentIndex(location);

    return Scaffold(
      body: Stack(
        children: [
          widget.child,
          const AiFloatingButton(),
        ],
      ),
      extendBody: true,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: GlassBottomNav(
            currentIndex: currentIndex,
            onTap: _onTabTap,
            items: _navItems,
          ),
        ),
      ),
    );
  }
}

// Keep enum for backward compat if referenced elsewhere
enum AppTab { home, today, journal, analytics, settings }
