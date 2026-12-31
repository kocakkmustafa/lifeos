import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lifeos/features/transfer/transfer_problem.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Hata kutusu: dürüst metin (ham hata değil) + gerektiğinde destek yolu.
class TransferMessageBox extends StatelessWidget {
  const TransferMessageBox({
    super.key,
    required this.message,
    this.offersSupport = false,
  });

  final String message;
  final bool offersSupport;

  @override
  Widget build(BuildContext context) {
    final palette = LifePalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Container(
      key: const ValueKey('transfer-message'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.bgInset,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: TextStyle(color: palette.inkPrimary, height: 1.45),
          ),
          if (offersSupport) ...[
            const SizedBox(height: 8),
            TextButton(
              key: const ValueKey('transfer-contact-support'),
              onPressed: () =>
                  launchUrl(supportMailUri(l10n.supportMailHealthNote)),
              child: Text(l10n.xferContactSupport),
            ),
          ],
        ],
      ),
    );
  }
}

/// The support mail: only [healthNote], what a health detail written in it is
/// used for (L2-173), above the place where the person writes.
Uri supportMailUri(String healthNote) => Uri(
  scheme: 'mailto',
  path: kTransferSupportEmail,
  query: 'body=${Uri.encodeComponent('$healthNote\n\n')}',
);

/// Başarı / yeniden başlatma isteği. Başarıdan sonra çalışan uygulamanın
/// bağlantıları eski veriye aittir: bu görünüm tek çıkıştır, geri yok.
class TransferDoneView extends StatelessWidget {
  const TransferDoneView({super.key, this.asideNote = false});

  final bool asideNote;

  @override
  Widget build(BuildContext context) {
    final palette = LifePalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      key: const ValueKey('transfer-done'),
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_outline, size: 40, color: palette.success),
          const SizedBox(height: 16),
          Text(
            l10n.xferRestoreDoneTitle,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: palette.inkPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.xferRestoreDoneBody,
            style: TextStyle(color: palette.inkSecondary, height: 1.45),
          ),
          if (asideNote) ...[
            const SizedBox(height: 12),
            Text(
              l10n.xferRestoreAsideNote,
              style: TextStyle(color: palette.inkTertiary, height: 1.45),
            ),
          ],
        ],
      ),
    );
  }
}
