import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/runtime_flags.dart';
import '../../core/services/auth_service.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/today/today_screen.dart';


import '../../features/memory/smart_memory_service.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.tab});

  final AppTab tab;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  void initState() {
    super.initState();
    // Background check for weekly summary
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SmartMemoryService.checkForWeeklySummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authUserProvider);
    final authService = ref.watch(authServiceProvider);
    final user = authState.value ?? authService.currentUser;
    // ... (rest of the build method logic)
    if (kForceAuthOnStart && user == null) {
      return const AuthScreen(popOnSuccess: false);
    }

    final index = widget.tab == AppTab.home ? 0 : 1;
    final content = _tabForIndex(index);
    return Scaffold(
      body: kE2E
          ? content
          : IndexedStack(
              index: index,
              children: const [
                HomeScreen(),
                TodayScreen(),
              ],
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        type: BottomNavigationBarType.fixed,
        onTap: (i) {
          context.go(i == 0 ? '/home' : '/today');
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.today),
            label: 'Today',
          ),
        ],
      ),
    );
  }

  Widget _tabForIndex(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
      default:
        return const TodayScreen();
    }
  }
}

enum AppTab { home, today }
