import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/summary_providers.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/connectivity_service.dart';
import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/app/shell/dock_sections.dart';
import 'package:lifeos/app/shell/pending_withdrawal_banner.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/pending_withdrawal.dart';
import 'package:lifeos/features/settings/guest_memory_question.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/features/transfer/presentation/legacy_backup_notice.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/status_bar_style.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Persistent app shell — Gümüş Erik (LIFE-UI-01).
///
/// Enforces the auth gate, triggers the weekly-summary listener and hosts the
/// ONE dock (Bugün · Keşfet · logo · İçgörü · Ben). The dock floats over the
/// screen; its height is injected into `MediaQuery.padding.bottom`, so every
/// `SafeArea` screen ends above it. [location] is the current route path; the
/// dock shows only for paths in `dock_sections.dart` and hides while the
/// keyboard is open. `/chat` is a root-level full-page route outside the
/// shell, so the dock is hidden while the chat is open by construction.
class AppShell extends ConsumerStatefulWidget {
  final Widget child;

  /// Current route path (null → no dock; used by plain tests).
  final String? location;

  const AppShell({super.key, required this.child, this.location});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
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

    final section = widget.location == null
        ? null
        : dockSectionForPath(widget.location!);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final showDock = section != null && !keyboardOpen;
    final media = MediaQuery.of(context);
    final dockExtent = LifeMainTabs.extentOf(context);

    final offline = connectivity == ConnectivityState.offline;
    final offlineColor = LifePalette.of(
      context,
    ).warning.withValues(alpha: 0.95);
    final bannerShown =
        ref.watch(pendingWithdrawalNoticeProvider) !=
        PendingWithdrawalNotice.none;
    // L2-026: eski açık yedekler. İzin afişi öncelikli (aynı anda tek afiş);
    // kararın verildiği ekranda aynı bilgi kartta durur.
    final legacy = ref.watch(legacyBackupNoticeProvider).value;
    final legacyShown =
        legacy != null &&
        !legacy.isEmpty &&
        !bannerShown &&
        widget.location != '/settings/backup' &&
        widget.location != '/settings/transfer';
    final topBars = offline || bannerShown || legacyShown;

    // Üst şeritler (çevrimdışı, YENİ-56 afişi) içeriği iter: üst üste binmez,
    // çentik payını yalnız ilk görünen şerit kullanır, içerik payı bırakır.
    // L2-026 dönüşü: kabuğun zemini de çubuk biçimini verir; bir şerit
    // kapanınca (Şimdilik kalsın, bağlantı geldi, Göz at) şeridin biçimi
    // durum çubuğunda kalmaz. Şerit ve kendi biçimi olan sayfa önceliklidir.
    return StatusBarStripRegion(
      background: LifePalette.of(context).bgPrimary,
      child: Stack(
        children: [
          Column(
            children: [
              // L2-026 dönüşü: şerit çentik payını da kendi rengiyle boyar
              // (pay dışarıda kalınca durum çubuğu siyah kalıyordu).
              if (offline)
                StatusBarStripRegion(
                  background: offlineColor,
                  child: Material(
                    key: const ValueKey('offline-strip'),
                    color: offlineColor,
                    child: SafeArea(
                      bottom: false,
                      child: SizedBox(
                        width: double.infinity,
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
                              // Büyük yazıda satıra sığmazsa alt satıra iner.
                              Flexible(
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.appShellOfflineBanner,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: LifePalette.of(context).onAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              // YENİ-56: izinler açılışta kapatıldıysa tek seferlik bilgi afişi.
              PendingWithdrawalBanner(avoidTopInset: !offline),
              if (legacyShown)
                LegacyBackupBanner(summary: legacy, avoidTopInset: !offline),
              Expanded(
                child: MediaQuery(
                  data: showDock
                      ? media.copyWith(
                          padding: media.padding.copyWith(
                            top: topBars ? 0 : null,
                            bottom: dockExtent,
                          ),
                        )
                      : topBars
                      ? media.copyWith(padding: media.padding.copyWith(top: 0))
                      : media,
                  child: widget.child,
                ),
              ),
            ],
          ),
          if (showDock)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: LifeGlassGroup(child: LifeMainTabs(activeId: section)),
            ),
          const GuestMemoryQuestion(),
        ],
      ),
    );
  }
}

// Keep enum for backward compat if referenced elsewhere
enum AppTab { home, today, journal, analytics, settings }
