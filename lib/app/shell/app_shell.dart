import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/summary_providers.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/l10n/app_localizations.dart';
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
    // v2 L-044 — özet hattının dinleyicisini kurar (yerel-yalnız hesap,
    // ağ çağrısı yok).
    //
    // ⚠️ DÜZELTME (adversarial tur, 2026-07-27): "motorun fişini takar"
    // demiştim — YARIM DOĞRU. Abonelik gerçekten kuruluyor (auth kapısından
    // önce, provider autoDispose değil) ama dinlediği veri yoluna kimse
    // YAYIN YAPMIYOR: `LogChangedEvent` yayan beş nokta da
    // `if (domainEventBus != null)` korumalı ve `domainEventBus:` parametresi
    // kompozisyon kökünde hiçbir write-repo'ya VERİLMİYOR. Üstelik günlük
    // logların asıl yazarları (routine_repository, study_log_service,
    // ai_entry_apply_service) o repo'lardan hiç geçmiyor.
    // Fiş prizde ama prizde elektrik yok → DEFTER L-056.
    // Ekranın DOĞRU sayı göstermesi buna bağlı değil: `weeklySummaryProvider`
    // her görüntülemede yeniden hesaplıyor.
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
                color: LifePalette.of(context).warning.withValues(alpha: 0.95),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.cloud_off,
                        size: 14,
                        color: LifePalette.of(context).onAccent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        AppLocalizations.of(context)!.appShellOfflineBanner,
                        style: TextStyle(
                          color: LifePalette.of(context).onAccent,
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
