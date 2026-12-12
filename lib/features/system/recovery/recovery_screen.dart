// ignore_for_file: use_build_context_synchronously
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/integrity/recovery_orchestrator.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/features/transfer/presentation/transfer_restore_view.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Production recovery screen when DB boot fails. Retry or reset local data.
class RecoveryScreen extends StatefulWidget {
  final VoidCallback onRetry;
  final DbBootStatus status;
  final Object? error;

  const RecoveryScreen({
    super.key,
    required this.onRetry,
    required this.status,
    this.error,
  });

  @override
  State<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends State<RecoveryScreen> {
  /// Language-neutral confirmation token the user must type verbatim.
  static const String _resetToken = 'RESET';

  bool _isWiping = false;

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

  String get _errorMessage => _keyMissing
      ? _keyMissingBody
      : _keyAccessUnavailable
      ? AppLocalizations.of(context)!.sysRecoveryKeyAccessUnavailable
      : RecoveryOrchestrator.getInstruction(widget.error);

  Future<void> _handleReset() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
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
        } catch (e, st) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(failureSnackBar(context, appFailureFrom(e, st)));
          }
        } finally {
          if (mounted) setState(() => _isWiping = false);
        }
      }
    }
  }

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
              _WordSafeTitle(
                text: l10n.sysRecoveryDbFailed,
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
                      backgroundColor: LifePalette.of(context).accent, // accent
                      foregroundColor: LifePalette.of(context).onAccent,
                      minimumSize: const Size.fromHeight(48),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(l10n.sysRecoveryRetry),
                  ),
                ),
                if (_keyMissing) ...[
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
                  Text(
                    l10n.sysRecoveryKeyMissingResetNote,
                    style: TextStyle(
                      fontSize: 12,
                      color: LifePalette.of(context).inkTertiary,
                      height: 1.5,
                    ),
                  ),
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
                ] else if (!_keyAccessUnavailable) ...[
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

/// Başlık, büyük yazı ölçeğinde bile kelime ortasından bölünmez: en uzun
/// kelime mevcut genişliğe sığmıyorsa yazı ölçeği yalnız bu başlık için
/// kademeli olarak küçültülür (LIFE-A11Y-02). Çok satırlı akış korunur.
class _WordSafeTitle extends StatelessWidget {
  final String text;
  final TextStyle style;
  const _WordSafeTitle({required this.text, required this.style});

  @override
  Widget build(BuildContext context) {
    final fontSize = style.fontSize ?? 14;
    final system = MediaQuery.textScalerOf(context);
    final systemScale = system.scale(fontSize) / fontSize;
    final direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        var scale = systemScale;
        if (constraints.maxWidth.isFinite) {
          var longest = 0.0;
          for (final word in text.split(RegExp(r'\s+'))) {
            if (word.isEmpty) continue;
            final painter = TextPainter(
              text: TextSpan(text: word, style: style),
              textDirection: direction,
              textScaler: TextScaler.noScaling,
            )..layout();
            longest = math.max(longest, painter.width);
            painter.dispose();
          }
          if (longest > 0) {
            // %2 pay: harf aralığı/ölçüm yuvarlama farkı kelimeyi bölmesin.
            scale = math.min(scale, constraints.maxWidth / (longest * 1.02));
          }
        }
        return Text(
          text,
          style: style,
          textScaler: TextScaler.linear(math.max(scale, 0.1)),
        );
      },
    );
  }
}
