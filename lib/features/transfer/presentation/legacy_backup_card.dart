import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

/// Eski düz yedek dosyaları varsa kullanıcıya sorar. Onaysız hiçbir şey
/// silinmez: "Sil" ayrıca bir onay penceresine götürür, "Şimdilik kalsın"
/// yalnız kartı gizler.
class LegacyBackupCard extends ConsumerStatefulWidget {
  const LegacyBackupCard({super.key});

  @override
  ConsumerState<LegacyBackupCard> createState() => _LegacyBackupCardState();
}

class _LegacyBackupCardState extends ConsumerState<LegacyBackupCard> {
  LegacyBackupSummary _summary = LegacyBackupSummary.none;
  bool _dismissed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final summary = await ref.read(legacyBackupGatewayProvider).scan();
      if (mounted) setState(() => _summary = summary);
    } catch (_) {
      // Sayılamazsa kart görünmez; hiçbir şey silinmez.
    }
  }

  Future<void> _confirmAndDelete() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.xferLegacyConfirmTitle),
        content: Text(l10n.xferLegacyConfirmBody),
        actions: [
          TextButton(
            key: const ValueKey('legacy-confirm-cancel'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.backupCancel),
          ),
          FilledButton(
            key: const ValueKey('legacy-confirm-delete'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.xferLegacyDelete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(legacyBackupGatewayProvider)
          .deleteWithConsent(const LegacyBackupDeletionConsent.userConfirmed());
      if (!mounted) return;
      setState(() {
        _summary = LegacyBackupSummary.none;
        _busy = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.xferLegacyDeleted)));
    } catch (_) {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_dismissed || _summary.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    return Card(
      key: const ValueKey('legacy-backup-card'),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.xferLegacyTitle,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(l10n.xferLegacyBody(_summary.fileCount)),
            const SizedBox(height: 6),
            Text(
              l10n.xferLegacyHint(l10n.xferFeatureName),
              style: TextStyle(color: palette.inkTertiary),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  key: const ValueKey('legacy-delete'),
                  onPressed: _busy ? null : _confirmAndDelete,
                  child: Text(l10n.xferLegacyDelete),
                ),
                TextButton(
                  key: const ValueKey('legacy-keep'),
                  onPressed: _busy
                      ? null
                      : () => setState(() => _dismissed = true),
                  child: Text(l10n.xferLegacyKeep),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
