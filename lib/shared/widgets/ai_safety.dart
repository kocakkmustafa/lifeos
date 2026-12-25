import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lifeos/core/localization/country_names.dart';
import 'package:lifeos/core/safety/crisis_lines.dart';
import 'package:lifeos/core/safety/mentor_limits_switch.dart';
import 'package:lifeos/core/safety/crisis_signal.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// F4 sınırı: kriz yönlendirmesi.
///
/// Kriz kartı metni yerelde gösterir; hiçbir şey gönderilmez. Eski kart
/// yardım hattı rehberi olarak ThroughLine'ın uluslararası dizinini
/// (findahelpline.com) açar. L2-103 ([kMentorLimits] açıkken): yalnız
/// telefonun bulunduğu ülke (mobil ağ, sonra saat dilimi; dil değil) için
/// resmi sayfasından okunmuş hatlar ([kCountryHelp]), kaynağı ve okunduğu
/// günle; ülke bilinmiyor ya da listede yoksa numara gösterilmez, yerel acil
/// numara söylenir.
const String kHelplineDirectoryUrl = 'https://findahelpline.com';

Future<void> showCrisisSupport(BuildContext context) async {
  // L2-103: after the card nothing automatic speaks in this run.
  CrisisPause.mark();
  final container = ProviderScope.containerOf(context, listen: false);
  final official = container.read(mentorLimitsOnProvider);
  final l10n = AppLocalizations.of(context)!;
  if (official) {
    // Where the phone is (mobile network, then time zone), never its
    // language; unknown gives no number.
    final country = await container.read(crisisCountryProvider)();
    if (!context.mounted) return;
    final help = helpFor(country);
    return showDialog<void>(
      context: context,
      builder: (ctx) => _OfficialCrisisCard(
        l10n: l10n,
        help: help,
        // The country's name in the app's language; every country with
        // help has one (test/core/localization/country_names_test.dart).
        country: help == null
            ? null
            : countryName(l10n, country) ?? country!.trim().toUpperCase(),
      ),
    );
  }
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

class _OfficialCrisisCard extends StatelessWidget {
  const _OfficialCrisisCard({
    required this.l10n,
    required this.help,
    required this.country,
  });

  final AppLocalizations l10n;
  final CountryHelp? help;

  /// The name of the country the numbers are for, where the phone seems to
  /// be, in the app's language; said on the card, since the person may be
  /// somewhere else.
  final String? country;

  @override
  Widget build(BuildContext context) {
    final help = this.help;
    final locale = Localizations.localeOf(context).toLanguageTag();
    String day(DateTime d) => DateFormat.yMMMd(locale).format(d);
    String host(String url) => Uri.parse(url).host;
    return AlertDialog(
      key: const ValueKey('crisis-support'),
      title: Text(l10n.crisisTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.crisisBodyOfficial),
            if (help == null || help.lines.isEmpty) ...[
              const SizedBox(height: 12),
              Text(
                l10n.crisisNoCheckedLine,
                key: const ValueKey('crisis-no-line'),
              ),
            ],
            if (help != null) ...[
              const SizedBox(height: 12),
              Text(
                l10n.crisisLinesCountry(country ?? ''),
                key: const ValueKey('crisis-country'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              for (final line in help.lines) ...[
                const SizedBox(height: 12),
                FilledButton.tonal(
                  key: ValueKey('crisis-line-${line.dial}'),
                  onPressed: () => _dial(line.dial),
                  child: Text(l10n.crisisCallLine(line.name, line.number)),
                ),
                Text(
                  l10n.crisisLineSource(host(line.sourceUrl), day(line.readOn)),
                  key: ValueKey('crisis-source-${line.dial}'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (help.emergency case final e?) ...[
                const SizedBox(height: 12),
                TextButton(
                  key: ValueKey('crisis-emergency-${e.dial}'),
                  onPressed: () => _dial(e.dial),
                  child: Text(l10n.crisisEmergencyNumber(e.number)),
                ),
                Text(
                  l10n.crisisLineSource(host(e.sourceUrl), day(e.readOn)),
                  key: ValueKey('crisis-emergency-source-${e.dial}'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.crisisClose),
        ),
      ],
    );
  }

  static void _dial(String digits) {
    launchUrl(Uri(scheme: 'tel', path: digits));
  }
}
