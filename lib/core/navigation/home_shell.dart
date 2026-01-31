import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/runtime_flags.dart';
import '../services/auth_service.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/analytics/analytics_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/today/today_screen.dart';
import '../../features/trackers/trackers_screen.dart';
import 'nav_index_provider.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static const _tabs = [
    _HomeTab(label: 'Home', icon: Icons.home),
    _HomeTab(label: 'Today', icon: Icons.today),
    _HomeTab(label: 'Trackers', icon: Icons.list_alt),
    _HomeTab(label: 'Analytics', icon: Icons.show_chart),
    _HomeTab(label: 'Settings', icon: Icons.settings),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authUserProvider);
    final authService = ref.watch(authServiceProvider);
    final user = authState.value ?? authService.currentUser;
    if (kForceAuthOnStart && user == null) {
      return const AuthScreen(popOnSuccess: false);
    }
    final index = ref.watch(navIndexProvider);

    final content = _tabForIndex(index);
    return Scaffold(
      body: kE2E
          ? content
          : IndexedStack(
              index: index,
              children: const [
                HomeScreen(),
                TodayScreen(),
                TrackersScreen(),
                AnalyticsScreen(),
                SettingsScreen(),
              ],
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        type: BottomNavigationBarType.fixed,
        onTap: (i) => ref.read(navIndexProvider.notifier).setIndex(i),
        items: _tabs
            .map(
              (t) => BottomNavigationBarItem(
                icon: Icon(t.icon),
                label: t.label,
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _tabForIndex(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const TodayScreen();
      case 2:
        return const TrackersScreen();
      case 3:
        return const AnalyticsScreen();
      case 4:
      default:
        return const SettingsScreen();
    }
  }
}

class _HomeTab {
  final String label;
  final IconData icon;

  const _HomeTab({required this.label, required this.icon});
}
