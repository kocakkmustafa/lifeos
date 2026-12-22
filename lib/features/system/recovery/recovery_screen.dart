// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';

import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/integrity/recovery_orchestrator.dart';
import 'package:lifeos/features/transfer/presentation/transfer_restore_view.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Production recovery screen when DB boot fails. Retry or reset local data.
class RecoveryScreen extends StatefulWidget {
  final VoidCallback onRetry;
  final DbBootStatus status;
  final Object? error;

  /// Silmesi başlamış ama bitmemiş bir sıfırlama var: [onRetry] onu sürdürür,
  /// geri yükleme önerilmez.
  final bool resetPending;

  const RecoveryScreen({
    super.key,
    required this.onRetry,
    required this.status,
    this.error,
    this.resetPending = false,
  });

  @override
  State<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends State<RecoveryScreen> {
  /// Language-neutral confirmation token the user must type verbatim.
  static const String _resetToken = 'RESET';

  bool _isWiping = false;

  /// Bu ekrandan başlatılan sıfırlama silme sırasında kaldı.
  bool _resetInterrupted = false;

  bool get _resetPending => widget.resetPending || _resetInterrupted;

  /// LIFE-142 PR3: "Eski telefonumdan yedeğim var" akışı bu ekranın içinde
  /// açılır (bu noktada bir Navigator/yönlendirici yoktur).
  bool _showTransfer = false;

  bool get _keyAccessUnavailable =>
      RecoveryOrchestrator.isKeyAccessUnavailable(widget.error);

  bool get _keyMissing =>
      RecoveryOrchestrator.isLocalDataKeyMissing(widget.error);

  /// "Set this phone up again from an encrypted computer backup" is only true
  /// on iOS (the keychain travels in an encrypted Finder/iTunes backup).
  /// Android keystore keys do not, so Android must not be promised that way.
  /// CİHAZ TESTİNE BAĞLI METİN (H1 🧪 5b): iOS cümlesi "şifreli bir bilgisayar
  /// yedeğinden yeniden kurun" doğrulanmazsa `sysRecoveryKeyMissingBody`dan
  /// çıkarılır. 2. paragraf iki platformda da özellik adını (`xferFeatureName`)
  /// yer tutucuyla aynen taşır.
  String get _keyMissingBody {
    final l10n = AppLocalizations.of(context)!;
    final feature = l10n.xferFeatureName;
    return Theme.of(context).platform == TargetPlatform.iOS
        ? l10n.sysRecoveryKeyMissingBody(feature)
        : l10n.sysRecoveryKeyMissingBodyAndroid(feature);
  }

  bool get _temporaryFault =>
      RecoveryOrchestrator.isTemporaryFault(widget.error);

  String get _errorMessage {
    final l10n = AppLocalizations.of(context)!;
    if (_resetPending) return l10n.sysRecoveryResetFailed(l10n.genericError);
    if (_keyMissing) return _keyMissingBody;
    if (_keyAccessUnavailable) return l10n.sysRecoveryKeyAccessUnavailable;
    if (_temporaryFault) return l10n.genericError;
    return RecoveryOrchestrator.getInstruction(widget.error);
  }

  Future<void> _handleReset() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(l10n.sysRecoveryResetTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.sysRecoveryResetWarning,
              style: TextStyle(
                color: LifePalette.of(context).danger,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.sysRecoveryResetIrreversible),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.sysRecoveryCancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: LifePalette.of(context).danger,
              foregroundColor: LifePalette.of(context).onAccent,
            ),
            child: Text(l10n.sysRecoveryResetEverything),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final typeReset = await showDialog<String>(
        context: context,
        builder: (ctx) {
          final controller = TextEditingController();
          return AlertDialog(
            scrollable: true,
            title: Text(l10n.sysRecoveryConfirmTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.sysRecoveryTypeToConfirm(_resetToken)),
                TextField(controller: controller, autofocus: true),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(l10n.sysRecoveryCancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(controller.text),
                child: Text(l10n.sysRecoveryConfirm),
              ),
            ],
          );
        },
      );

      if (typeReset == _resetToken) {
        setState(() => _isWiping = true);
        try {
          await SecureWipeService.wipeAllData();
          if (mounted) {
            widget.onRetry();
          }
        } catch (e) {
          final pending = await SecureWipeService.isResetPending();
          if (mounted) {
            setState(() => _resetInterrupted = pending);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.sysRecoveryResetFailed(e.toString())),
              ),
            );
          }
        } finally {
          if (mounted) setState(() => _isWiping = false);
        }
      }
    }
  }

  Widget _resetNote(AppLocalizations l10n) => Text(
    l10n.sysRecoveryKeyMissingResetNote,
    style: TextStyle(
      fontSize: 12,
      color: LifePalette.of(context).inkTertiary,
      height: 1.5,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_showTransfer) {
      return Scaffold(
        backgroundColor: LifePalette.of(context).bgPrimary,
        appBar: AppBar(title: Text(l10n.xferNewPhoneEntry)),
        body: SafeArea(
          child: TransferRestoreView(
            onBack: () => setState(() => _showTransfer = false),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: LifePalette.of(
        context,
      ).bgPrimary, // bgPrimary warm paper
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              Text(
                l10n.sysRecoverySecurityWarning,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.08 * 11,
                  color: LifePalette.of(context).danger, // danger
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.sysRecoveryDbFailed,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                  color: LifePalette.of(context).inkPrimary, // inkPrimary
                  height: 1.1,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.only(left: 14),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: LifePalette.of(context).danger,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  _errorMessage,
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    fontSize: 14,
                    color: LifePalette.of(context).inkSecondary, // inkSecondary
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              if (_isWiping)
                Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      LifePalette.of(context).accent,
                    ),
                  ),
                )
              else ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: widget.onRetry,
                    style: FilledButton.styleFrom(
                      // Yarım kalan sıfırlamada bu düğme silmeyi sürdürür; adı
                      // ve rengi bunu söyler.
                      backgroundColor: _resetPending
                          ? LifePalette.of(context).danger
                          : LifePalette.of(context).accent, // accent
                      foregroundColor: LifePalette.of(context).onAccent,
                      minimumSize: const Size.fromHeight(48),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      _resetPending
                          ? l10n.sysRecoveryResetEverything
                          : l10n.sysRecoveryRetry,
                    ),
                  ),
                ),
                if (_resetPending) ...[
                  const SizedBox(height: 10),
                  _resetNote(l10n),
                ] else if (_keyMissing) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      key: const ValueKey('recovery-transfer-entry'),
                      onPressed: () => setState(() => _showTransfer = true),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(l10n.xferNewPhoneEntry),
                    ),
                  ),
                  // LIFE-142: the explanation above comes first; reset stays
                  // available but is secondary (text button) with its own
                  // plain-language warning, never the primary action.
                  const SizedBox(height: 28),
                  _resetNote(l10n),
                  const SizedBox(height: 4),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: _handleReset,
                      style: TextButton.styleFrom(
                        foregroundColor: LifePalette.of(context).danger,
                      ),
                      child: Text(l10n.sysRecoveryResetLocalDestructive),
                    ),
                  ),
                ] else if (!_keyAccessUnavailable && !_temporaryFault) ...[
                  // Geçici mi kalıcı mı bilinmiyor ya da dosya bozuk: önce
                  // «Tekrar dene», sonra uyarısıyla sıfırlama.
                  const SizedBox(height: 28),
                  _resetNote(l10n),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _handleReset,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: LifePalette.of(context).danger,
                        side: BorderSide(color: LifePalette.of(context).line),
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(l10n.sysRecoveryResetLocalDestructive),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
