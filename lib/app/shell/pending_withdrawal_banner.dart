import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/pending_withdrawal.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/status_bar_style.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Açılışta bekleyen geri çekme yüzünden izinler kapatıldıysa tek seferlik
/// bilgi afişi (YENİ-56). Durum `none` iken hiçbir şey çizmez. "Tamam"
/// bildirimi temizler. Afiş izinleri AÇMAZ ve yeniden açma sözü vermez:
/// yeniden açma yolu rıza merkezi (LIFE-218) ile gelir.
class PendingWithdrawalBanner extends ConsumerWidget {
  const PendingWithdrawalBanner({super.key, this.avoidTopInset = true});

  /// Çentik/durum çubuğu payı bırakılsın mı (üstte çevrimdışı şeridi varsa
  /// pay onda kullanılmıştır).
  final bool avoidTopInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = ref.watch(pendingWithdrawalNoticeProvider);
    if (notice == PendingWithdrawalNotice.none) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    final text = notice == PendingWithdrawalNotice.loopStopped
        ? l10n.pendingWithdrawalBannerLoopStopped
        : l10n.pendingWithdrawalBannerClosed;
    final color = palette.warning.withValues(alpha: 0.95);
    // Tam genişlik ve okunur durum çubuğu (L2-026 dönüşü, aynı kabuk sütunu).
    return StatusBarStripRegion(
      background: color,
      child: Semantics(
        container: true,
        liveRegion: true,
        label: '${l10n.pendingWithdrawalBannerLabel}. $text',
        child: Material(
          key: const ValueKey('pending-withdrawal-banner'),
          color: color,
          child: SizedBox(
            width: double.infinity,
            child: SafeArea(
              top: avoidTopInset,
              bottom: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Text(
                        text,
                        style: TextStyle(color: palette.onAccent, fontSize: 13),
                      ),
                    ),
                    // Wrap: uzun çevirilerde dar ekranda iki düğme alt satıra
                    // iner, taşmaz.
                    Wrap(
                      alignment: WrapAlignment.end,
                      children: [
                        TextButton(
                          key: const ValueKey('pending-withdrawal-reopen'),
                          style: TextButton.styleFrom(
                            foregroundColor: palette.onAccent,
                          ),
                          // İzin AÇMAZ: yalnız bildirimi temizler ve rıza
                          // merkezine götürür (LIFE-218).
                          onPressed: () {
                            ref
                                .read(pendingWithdrawalNoticeProvider.notifier)
                                .acknowledge();
                            context.push(consentCenterPath);
                          },
                          child: Text(l10n.pendingWithdrawalBannerReopen),
                        ),
                        TextButton(
                          key: const ValueKey('pending-withdrawal-ok'),
                          style: TextButton.styleFrom(
                            foregroundColor: palette.onAccent,
                          ),
                          onPressed: () => ref
                              .read(pendingWithdrawalNoticeProvider.notifier)
                              .acknowledge(),
                          child: Text(l10n.pendingWithdrawalBannerOk),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
