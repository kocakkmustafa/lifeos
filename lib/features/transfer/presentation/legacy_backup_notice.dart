import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/app_health_logger.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/legacy_backup_cleanup.dart';
import 'package:lifeos/core/storage/legacy_backup_keep.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Eski düz yedeklere erişim: testte sahteyle değiştirilir.
abstract interface class LegacyBackupGateway {
  Future<LegacyBackupSummary> scan();
  Future<void> deleteWithConsent(LegacyBackupDeletionConsent consent);
}

class RealLegacyBackupGateway implements LegacyBackupGateway {
  const RealLegacyBackupGateway();

  @override
  Future<LegacyBackupSummary> scan() async {
    final summary = await LegacyBackupCleanup.scan();
    // Kullanıcı karar verene dek dosyalar cihaz yedeğine girmesin (silmez).
    if (!summary.isEmpty) await LegacyBackupCleanup.keepOutOfDeviceBackup();
    return summary;
  }

  @override
  Future<void> deleteWithConsent(LegacyBackupDeletionConsent consent) =>
      LegacyBackupCleanup.deleteWithConsent(consent);
}

final legacyBackupGatewayProvider = Provider<LegacyBackupGateway>(
  (ref) => const RealLegacyBackupGateway(),
);

/// Uygulama kabuğunun göstereceği eski açık yedekler; karar verilmişse boş.
/// Hesap değişince ve bir silme bitince yeniden bakılır.
///
/// Bakılamadıysa afiş çıkmaz, dosyalar durur ve hata uygulamanın kendi hata
/// günlüğüne yazılır (yalnız türü: ileti dosya yolu taşıyabilir). Klasör
/// yarıda okunamadıysa afiş en az sayıyla çıkar, hata yine yazılır. Kendiliğinden
/// yinelenmez; sonraki açılışta ve yukarıdaki değişimlerde yine bakılır.
final legacyBackupNoticeProvider = FutureProvider<LegacyBackupSummary>((
  ref,
) async {
  void refresh() => ref.invalidateSelf();
  final changes = Listenable.merge([
    ScopeService.changes,
    BackupLifecycle.erasureChanges,
  ]);
  changes.addListener(refresh);
  ref.onDispose(() => changes.removeListener(refresh));
  if (BackupLifecycle.isWiping) return LegacyBackupSummary.none;
  void log(String message, String type) {
    if (!ref.mounted) return;
    ref
        .read(appHealthLoggerProvider)
        .logError('legacy_backup', message, type, null);
  }

  try {
    // Önce tarama: karar "kalsın" olsa da klasör cihaz yedeği dışında kalır.
    final summary = await ref.read(legacyBackupGatewayProvider).scan();
    if (summary.unreadable case final type?) log('listing failed', type);
    return !summary.isEmpty && _kept() ? LegacyBackupSummary.none : summary;
  } catch (error) {
    log('scan failed', '${error.runtimeType}');
    return LegacyBackupSummary.none;
  }
});

/// Karar okunamıyorsa karar yok sayılır: sormak susmaktan güvenlidir.
bool _kept() {
  try {
    return LegacyBackupKeep.isActive(
      HiveService.readScopedMeta(),
      DateTime.now(),
    );
  } catch (_) {
    return false;
  }
}

/// Kullanıcı "Şimdilik kalsın" dedi.
Future<void> keepLegacyBackups(WidgetRef ref) async {
  // Kaydı beklerken ekran kapanabilir: kap önce alınır.
  final container = ProviderScope.containerOf(ref.context, listen: false);
  try {
    await HiveService.updateScopedMeta({
      kLegacyBackupKeepMetaKey: DateTime.now().millisecondsSinceEpoch,
    });
  } catch (_) {
    // Kayıt yazılamadı: sonraki bakışta yeniden sorulur, hiçbir şey silinmez.
  }
  container.invalidate(legacyBackupNoticeProvider);
}

/// Kabuk afişi: eski açık yedekler bulundu. Kendisi silmez; "Göz at" kararın
/// verildiği ekrana (yedekleme) götürür.
class LegacyBackupBanner extends ConsumerWidget {
  const LegacyBackupBanner({
    super.key,
    required this.summary,
    this.avoidTopInset = true,
  });

  final LegacyBackupSummary summary;

  /// Çentik payı bırakılsın mı (üstte başka bir şerit varsa pay ondadır).
  final bool avoidTopInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    // Kısa: dar ekranda ve büyük yazıda sayfa ve düğmeler görünür kalsın.
    // Ayrıntıyı ve başkasının kaydı olabileceğini "Göz at" sonrası kart söyler.
    final text = '${l10n.xferLegacyTitle}: ${summary.fileCount}';
    final button = TextButton.styleFrom(foregroundColor: palette.onAccent);
    return Semantics(
      container: true,
      liveRegion: true,
      label: text,
      child: Material(
        key: const ValueKey('legacy-backup-banner'),
        color: palette.warning.withValues(alpha: 0.95),
        child: SafeArea(
          top: avoidTopInset,
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Text(
                    text,
                    style: TextStyle(color: palette.onAccent, fontSize: 13),
                  ),
                ),
                Wrap(
                  alignment: WrapAlignment.end,
                  children: [
                    TextButton(
                      key: const ValueKey('legacy-banner-review'),
                      style: button,
                      onPressed: () => context.push('/settings/backup'),
                      child: Text(l10n.xferLegacyReview),
                    ),
                    TextButton(
                      key: const ValueKey('legacy-banner-keep'),
                      style: button,
                      onPressed: () => keepLegacyBackups(ref),
                      child: Text(l10n.xferLegacyKeep),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
