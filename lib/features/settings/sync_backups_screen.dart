import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/sync/resync_backup_restore.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

/// Senkron yedekleri (LIFE-P1-05k-D): "Yeniden eşitle" öncesi cihazda saklanan
/// son yedekler. Kullanıcı bir çalıştırmanın kayıtlarını geri yükleyebilir;
/// yedek silinmez.
class SyncBackupsScreen extends StatefulWidget {
  const SyncBackupsScreen({super.key, this.restore = _defaultRestore});

  /// Test seam: the restore call (defaults to [restoreResyncBackup]).
  final Future<ResyncRestoreResult> Function(ResyncBackupRun run) restore;

  static Future<ResyncRestoreResult> _defaultRestore(ResyncBackupRun run) =>
      restoreResyncBackup(run);

  @override
  State<SyncBackupsScreen> createState() => _SyncBackupsScreenState();
}

class _SyncBackupsScreenState extends State<SyncBackupsScreen> {
  late List<ResyncBackupRun> _runs = readResyncBackups();
  bool _busy = false;

  Future<void> _restore(ResyncBackupRun run) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.syncBackupsRestoreAction),
        content: Text(l10n.syncBackupsConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.settingsCancelButton),
          ),
          FilledButton(
            key: const Key('syncBackupRestoreConfirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.syncBackupsRestoreAction),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final result = await widget.restore(run);
      messenger.showSnackBar(
        stayingSnackBar(
          l10n.syncBackupsRestored(result.restored, result.skipped),
          matter: Matter.syncBackups,
        ),
      );
    } catch (e, st) {
      if (mounted) {
        messenger.showSnackBar(
          failureSnackBar(
            context,
            appFailureFrom(e, st),
            matter: Matter.syncBackups,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _runs = readResyncBackups();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final fmt = DateFormat.yMMMd(locale).add_Hm();
    return LifeScreenScaffold(
      title: l10n.syncBackupsTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.syncBackupsIntro, style: LifeType.caption(context)),
          const SizedBox(height: 16),
          if (_runs.isEmpty)
            Text(l10n.syncBackupsEmpty, style: LifeType.body(context)),
          for (final run in _runs) ...[
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.syncBackupsRunTitle(
                      fmt.format(run.at),
                      run.records.length,
                    ),
                    style: LifeType.h2(context),
                  ),
                  const SizedBox(height: 8),
                  for (final r in run.records.take(5))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        r.label.isEmpty ? '—' : r.label,
                        style: LifeType.body(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  if (run.records.length > 5)
                    Text(
                      l10n.syncBackupsMore(run.records.length - 5),
                      style: LifeType.caption(context),
                    ),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: Key('syncBackupRestore_${run.runId}'),
                    onPressed: _busy ? null : () => _restore(run),
                    child: Text(l10n.syncBackupsRestoreAction),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
