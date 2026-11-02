import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lifeos/l10n/app_localizations.dart';

/// F4 sınırı: kriz yönlendirmesi.
///
/// Kriz kartı metni yerelde gösterir; hiçbir şey gönderilmez. Yardım hattı
/// rehberi ThroughLine'ın uluslararası dizini (findahelpline.com); acil
/// numara Türkiye için 112, diğer dillerde "yerel acil numara".
const String kHelplineDirectoryUrl = 'https://findahelpline.com';

Future<void> showCrisisSupport(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('crisis-support'),
      title: Text(l10n.crisisTitle),
      content: Text(l10n.crisisBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(l10n.crisisClose),
        ),
        FilledButton(
          onPressed: () {
            launchUrl(
              Uri.parse(kHelplineDirectoryUrl),
              mode: LaunchMode.externalApplication,
            );
          },
          child: Text(l10n.crisisFindHelpline),
        ),
      ],
    ),
  );
}
