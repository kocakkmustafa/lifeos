import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/summary_providers.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/connectivity_service.dart';
import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/features/memory/smart_memory_service.dart';
import 'package:lifeos/shared/design/tokens.dart';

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
    // v2 L-044 — haftalık/aylık özet hattını AÇAR.
    // `SummaryEventListener` domain olay veri yoluna abone olup değişen
    // günlerin özetini yeniden hesaplatıyor; ama `summaryEventListenerProvider`
    // lib içinde HİÇ izlenmiyordu → Riverpod dinleyiciyi hiç kurmuyordu →
    // `WeeklySummaries`/`MonthlySummaries` üretimde HİÇ yazılmıyordu.
    // Motor yazılmıştı, fişi takılı değildi (L-042 deseni).
    // Yerel-yalnız hesap: ağ çağrısı yok, gizlilik yüzeyi değişmez.
    ref.watch(summaryEventListenerProvider);

    final authState = ref.watch(authUserProvider);
    final authService = ref.watch(authServiceProvider);
    final user = authState.value ?? authService.currentUser;
    final connectivity = ref.watch(connectivityProvider).value;

    if (kForceAuthOnStart && user == null) {
      return const AuthScreen(popOnSuccess: false);
    }

    // Global offline banner — sayfa içeriği üstünde ince şerit.
    return Stack(
      children: [
        widget.child,
        if (connectivity == ConnectivityState.offline)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Material(
                color: LifeTokens.warning.withValues(alpha: 0.95),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_off,
                          size: 14, color: Color(0xFFFAF9F6)),
                      SizedBox(width: 6),
                      Text(
                        'Çevrimdışı — değişikliklerin yerel kaydediliyor',
                        style: TextStyle(
                          color: Color(0xFFFAF9F6),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// Keep enum for backward compat if referenced elsewhere
enum AppTab { home, today, journal, analytics, settings }
