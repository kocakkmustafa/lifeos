import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/sync_recovery/presentation/sync_recovery_ui_contract.dart';
import 'package:lifeos/features/sync_recovery/presentation/sync_recovery_widgets.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/glass_button.dart';

/// LIFE-197: yeni telefonda kurtarma koduyla veriyi açma. Kodsuz yol (eşli cihaz
/// ya da yeni başlama) ekranda açıkça ve sonucuyla birlikte sunulur.
class RecoveryCodeRestoreScreen extends ConsumerStatefulWidget {
  const RecoveryCodeRestoreScreen({
    super.key,
    this.onRestored,
    this.onUsePairedDevice,
    this.onStartFresh,
  });

  final VoidCallback? onRestored;
  final VoidCallback? onUsePairedDevice;
  final VoidCallback? onStartFresh;

  @override
  ConsumerState<RecoveryCodeRestoreScreen> createState() =>
      _RecoveryCodeRestoreScreenState();
}

class _RecoveryCodeRestoreScreenState
    extends ConsumerState<RecoveryCodeRestoreScreen> {
  final _input = TextEditingController();
  bool _busy = false;
  bool _noCode = false;
  bool _done = false;
  RecoveryRestoreResult? _result;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    if (_busy || _done) return;
    setState(() {
      _busy = true;
      _result = null;
    });
    RecoveryRestoreResult result;
    try {
      result = await ref
          .read(syncRecoveryUiServiceProvider)
          .restoreWithRecoveryCode(normalizeRecoveryCode(_input.text));
    } catch (_) {
      // İstisna iletisi kod içerebilir: yazılmaz, "servis yok" gösterilir.
      result = RecoveryRestoreResult.unavailable;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = result;
      _done = result == RecoveryRestoreResult.restored;
    });
    if (result == RecoveryRestoreResult.restored) {
      if (widget.onRestored != null) {
        widget.onRestored!();
      } else {
        Navigator.of(context).maybePop(true);
      }
    }
  }

  String? _message(AppLocalizations l10n) => switch (_result) {
    RecoveryRestoreResult.restored => l10n.syncRestoreSuccess,
    RecoveryRestoreResult.formatInvalid => l10n.syncRecoveryErrorFormat,
    RecoveryRestoreResult.wrongCode => l10n.syncRestoreErrorWrong,
    RecoveryRestoreResult.noRecoveryRecord => l10n.syncRestoreErrorNoRecord,
    RecoveryRestoreResult.network => l10n.syncRecoveryErrorNetwork,
    RecoveryRestoreResult.unavailable => l10n.syncRecoveryErrorUnavailable,
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final message = _message(l10n);
    final ok = _result == RecoveryRestoreResult.restored;
    return LifeScreenScaffold(
      title: l10n.syncRestoreTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.syncRestoreIntro, style: LifeType.body(context)),
          const SizedBox(height: 16),
          RecoveryCodeField(
            key: const Key('syncRestoreField'),
            controller: _input,
            label: l10n.syncRecoveryInputLabel,
            enabled: !_busy,
            onChanged: (_) => setState(() => _result = null),
          ),
          if (message != null) ...[
            const SizedBox(height: 12),
            RecoveryNotice(
              key: const Key('syncRestoreResult'),
              text: message,
              tone: ok ? RecoveryNoticeTone.success : RecoveryNoticeTone.danger,
              live: true,
            ),
          ],
          const SizedBox(height: 16),
          GlassButton(
            key: const Key('syncRestoreAction'),
            label: l10n.syncRestoreAction,
            variant: GlassButtonVariant.primary,
            size: GlassButtonSize.large,
            expand: true,
            loading: _busy,
            onPressed: _busy || _done || _input.text.trim().isEmpty
                ? null
                : _restore,
          ),
          const SizedBox(height: 24),
          TextButton(
            key: const Key('syncRestoreNoCode'),
            onPressed: () => setState(() => _noCode = !_noCode),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            child: Text(l10n.syncRestoreNoCodeAction),
          ),
          if (_noCode) ...[
            const SizedBox(height: 8),
            RecoveryWarningCard(text: l10n.syncRestoreNoCodeBody),
            const SizedBox(height: 12),
            GlassButton(
              key: const Key('syncRestoreUsePaired'),
              label: l10n.syncRestoreUsePairedAction,
              expand: true,
              onPressed: widget.onUsePairedDevice,
            ),
            const SizedBox(height: 8),
            GlassButton(
              key: const Key('syncRestoreStartFresh'),
              label: l10n.syncRestoreStartFreshAction,
              variant: GlassButtonVariant.ghost,
              expand: true,
              onPressed: widget.onStartFresh,
            ),
          ],
        ],
      ),
    );
  }
}
