import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/application/sources/health_source_connect.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/sources/source_switch.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/sources/health_source_connect_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';

/// Apple Health / Health Connect primary-feature kartı (Apple 2.5.1).
///
/// Bağlam: HealthKit/Health Connect entegrasyonu (healthSyncProvider) vardı
/// ama HİÇBİR UI'a bağlı değildi → reviewer 2 kez "primary feature
/// görünmüyor" diye reddetti. Bu kart, sağlık-veri senkronunu kullanıcının
/// (ve reviewer'ın) ilk bakışta gördüğü belirgin, çalışan bir yüzeye taşır:
/// Health panosunun en üstü + Today.
///
/// Davranış:
///  - Bağlı değil → değer önerisi + Bağlan (connect() → izin + ilk senkron)
///  - Apple isteği tamamlandı → okuma izni iddiası olmadan kaynak + açıklama
///  - Android bağlı → kaynak adı + bugünkü adım + Şimdi senkronla
///  - Misafir / LifeOS sağlık izni yok → giriş ya da izin ekranı
///  - Sistem reddetti → Ayarlar yönlendirmesi (akış kesilmez)
class HealthConnectCard extends ConsumerWidget {
  const HealthConnectCard({
    super.key,
    this.compact = false,
    this.sourceStrip = kSourceStrip,
  });

  /// Today'de daha küçük; Health panosunda tam.
  final bool compact;

  /// L2-152: the strip's switch (off in release). While on and the phone's
  /// health source is offered, Connect opens the strip's connect screen
  /// (first read, preview, save after yes) instead of the old sync.
  final bool sourceStrip;

  static bool get _isApple =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(healthSyncProvider);
    final source = _isApple ? l10n.healthSourceApple : l10n.healthSourceAndroid;

    final connected = state.connected;
    final syncing = state.syncInProgress;
    final steps = state.dailyData?.steps;
    // With the strip on and the phone's source offered, the button opens
    // the strip's connect screen, also for a person the old sync connected.
    final opensStrip =
        sourceStrip && HealthSourceConnects.current?.offered != null;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 14 : 18),
      decoration: BoxDecoration(
        color: connected
            ? LifePalette.of(context).bgElevated
            : LifePalette.of(context).bgPrimary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: connected
              ? LifePalette.of(context).line
              : LifePalette.of(context).domainHealth,
          width: connected ? 1 : 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      connected ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: LifePalette.of(context).domainHealth,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        connected ? source : l10n.healthConnectTitle,
                        style: LifeType.h2(context).copyWith(fontSize: 16),
                      ),
                    ),
                  ],
                ),
                if (connected && !_isApple)
                  Text(
                    '✓ ${l10n.healthConnectConnected}',
                    style: LifeType.caption(context).copyWith(
                      color: LifePalette.of(context).success,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (connected && _isApple) ...[
            // HealthKit completes the request even when every READ is denied.
            // Neither this persisted handshake nor a sample verifies all grants.
            Text(
              l10n.healthConnectAppleRequestCompleted,
              style: LifeType.caption(context).copyWith(fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.healthConnectAppleReadAccessHint,
              style: LifeType.caption(
                context,
              ).copyWith(fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 8),
          ],
          if (!connected)
            Text(
              l10n.healthConnectBody(source),
              style: LifeType.caption(
                context,
              ).copyWith(fontSize: 13, height: 1.5),
            )
          else if (steps != null && steps > 0)
            Text(
              l10n.healthConnectStepsToday(steps),
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifePalette.of(context).inkSecondary,
              ),
            ),
          if (state.failure != null) ...[
            const SizedBox(height: 8),
            FailureDetailBlock(
              failure: state.failure!,
              style: LifeType.caption(
                context,
              ).copyWith(fontSize: 12, color: LifePalette.of(context).warning),
            ),
          ] else if (state.error != null)
            ..._stopped(context, ref, l10n, source, state.error!),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: FilledButton(
              onPressed: syncing
                  ? null
                  : () async {
                      HapticFeedback.lightImpact();
                      final strip = sourceStrip
                          ? HealthSourceConnects.current
                          : null;
                      final id = strip?.offered;
                      if (strip != null && id != null) {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => HealthSourceConnectScreen(
                              connector: strip,
                              sourceId: id,
                            ),
                          ),
                        );
                      } else if (connected) {
                        await ref.read(healthSyncProvider.notifier).syncNow();
                      } else {
                        await ref.read(healthSyncProvider.notifier).connect();
                      }
                    },
              style: FilledButton.styleFrom(
                backgroundColor: connected
                    ? LifePalette.of(context).bgInset
                    : LifePalette.of(context).domainHealth,
                foregroundColor: connected
                    ? LifePalette.of(context).inkPrimary
                    : LifePalette.of(context).bgPrimary,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                textStyle: LifeType.body(
                  context,
                ).copyWith(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              child: syncing
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 8),
                        Flexible(child: Text(l10n.healthConnectSyncing)),
                      ],
                    )
                  : Text(
                      connected && !opensStrip
                          ? l10n.healthConnectSyncNow
                          : l10n.healthConnectCta,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// Why Connect went no further. The phone's settings are named only when
  /// the system itself refused; what LifeOS lacks comes with its way on.
  List<Widget> _stopped(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    String source,
    String error,
  ) {
    final String text;
    Widget? way;
    if (error == HealthSyncNotifier.consentRequiredError) {
      // Read live: after the sign-in or the consent the sentence is over.
      final account = ref.watch(consentAccountIdProvider);
      if (ref
          .watch(consentSnapshotProvider)
          .isGranted(ConsentPurpose.health, accountId: account)) {
        return const [];
      }
      final (label, location) = account == null
          ? (l10n.authSignIn, '/auth')
          : (l10n.consentCardOpen, '$consentCenterPath?missing=health');
      text = account == null
          ? l10n.healthNeedsSignIn
          : l10n.healthNeedsPermission(source);
      way = TextButton(
        key: const ValueKey('health-card-way-on'),
        onPressed: () => context.push(location),
        child: Text(label),
      );
    } else {
      text = error == HealthSyncNotifier.permissionsDeniedError
          ? l10n.healthConnectDenied
          : l10n.srcStateError;
    }
    return [
      const SizedBox(height: 8),
      Text(
        text,
        style: LifeType.caption(
          context,
        ).copyWith(fontSize: 12, color: LifePalette.of(context).warning),
      ),
      ?way,
    ];
  }
}
