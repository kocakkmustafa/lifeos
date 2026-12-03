import 'package:flutter/material.dart';

import 'package:lifeos/features/transfer/presentation/transfer_widgets.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Açılışta yarım kalan taşıma tamamlandı: kapatıp yeniden açma isteği.
class TransferRestartScreen extends StatelessWidget {
  const TransferRestartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      body: const SafeArea(child: TransferDoneView()),
    );
  }
}

/// Açılışta yarım kalan taşıma sürdürülemedi. Normal açılış yok; kullanıcı
/// yeniden dener ya da taşımayı bırakır (hiçbir dosya silinmez).
class TransferResumeFailedScreen extends StatelessWidget {
  const TransferResumeFailedScreen({
    super.key,
    required this.onRetry,
    required this.onAbandon,
  });

  final VoidCallback onRetry;
  final VoidCallback onAbandon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    return Scaffold(
      backgroundColor: palette.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          key: const ValueKey('transfer-resume-failed'),
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              Text(
                l10n.xferResumeFailedTitle,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w500,
                  color: palette.inkPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.xferResumeFailedBody,
                style: TextStyle(color: palette.inkSecondary, height: 1.5),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const ValueKey('transfer-resume-retry'),
                  onPressed: onRetry,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(l10n.sysRecoveryRetry),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  key: const ValueKey('transfer-resume-abandon'),
                  onPressed: onAbandon,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(l10n.xferResumeAbandon),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
