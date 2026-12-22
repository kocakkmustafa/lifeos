import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/legacy_backup_cleanup.dart';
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

/// L2-026: "Şimdilik kalsın" kararı. Kararı verenin kendi alanında durur
/// (hesap silinince gider), başka hesap adına konuşmaz ve [period] dolunca
/// biter. O günden beri bu telefondan bir hesap silindiyse de biter: kalan
/// dosyalar artık silinen kişinin olabilir, kalan kişiye yeniden sorulur.
abstract final class LegacyBackupKeep {
  static const String metaKey = 'legacyBackupKeep';
  static const Duration period = Duration(days: 30);

  static int _scopeCount() {
    final scopes = HiveService.readAppMeta()?['scopes'];
    return scopes is Map ? scopes.length : 0;
  }

  static bool isActive(DateTime now) {
    final record = HiveService.readScopedMeta()[metaKey];
    if (record is! Map) return false;
    final at = record['atMs'];
    final scopes = record['scopes'];
    if (at is! int || scopes is! int) return false;
    final age = now.millisecondsSinceEpoch - at;
    // Saat geri alınmışsa karar geçersiz: sormak susmaktan güvenlidir.
    return age >= 0 && age < period.inMilliseconds && _scopeCount() >= scopes;
  }

  static Future<void> record(DateTime now) async {
    // İlk kayıt bu alanı kendisi açar; sayı onu da içersin.
    if (HiveService.readScopedMeta().isEmpty) {
      await HiveService.updateScopedMeta({metaKey: null});
    }
    await HiveService.updateScopedMeta({
      metaKey: {'atMs': now.millisecondsSinceEpoch, 'scopes': _scopeCount()},
    });
  }
}

/// Uygulama kabuğunun göstereceği eski açık yedekler; karar verilmişse boş.
/// Hesap değişince ve bir silme bitince yeniden bakılır.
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
  try {
    // Önce tarama: karar "kalsın" olsa da klasör cihaz yedeği dışında kalır.
    final summary = await ref.read(legacyBackupGatewayProvider).scan();
    return LegacyBackupKeep.isActive(DateTime.now())
        ? LegacyBackupSummary.none
        : summary;
  } catch (_) {
    return LegacyBackupSummary.none;
  }
});

/// Kullanıcı "Şimdilik kalsın" dedi.
Future<void> keepLegacyBackups(WidgetRef ref) async {
  // Kaydı beklerken ekran kapanabilir: kap önce alınır.
  final container = ProviderScope.containerOf(ref.context, listen: false);
  try {
    await LegacyBackupKeep.record(DateTime.now());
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
    final body = l10n.xferLegacyBody(summary.fileCount);
    final button = TextButton.styleFrom(foregroundColor: palette.onAccent);
    return Semantics(
      container: true,
      liveRegion: true,
      label: '${l10n.xferLegacyTitle}. $body',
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
                    body,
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
