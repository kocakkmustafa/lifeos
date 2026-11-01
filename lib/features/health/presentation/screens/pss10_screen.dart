import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';

/// Read-only PSS-10 history screen.
///
/// New questionnaire collection was removed by owner decision and the
/// instrument's item wording is not shipped. The route remains so old links
/// land here: it explains the removal and shows an existing result unchanged.
///
/// Reference: Cohen, S., Kamarck, T., & Mermelstein, R. (1983).
class PSS10Screen extends ConsumerWidget {
  const PSS10Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    final previous = ref.watch(latestPSS10Provider);
    return Scaffold(
      backgroundColor: palette.bgPrimary,
      appBar: AppBar(
        title: Text(
          l10n.healthPss10ScreenTitle,
          style: TextStyle(
            color: palette.inkPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: palette.bgPrimary,
        scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: IconThemeData(color: palette.inkPrimary, size: 18),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.healthPss10CollectionPaused),
            if (previous != null) ...[
              const SizedBox(height: 12),
              Text(l10n.healthStressPss10LatestScore(previous.totalScore)),
              Text(
                l10n.healthStressPss10Completed(
                  '${previous.date.day}/${previous.date.month}/${previous.date.year}',
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(l10n.healthPss10ResultDisclaimer),
            const SizedBox(height: 12),
            Text(
              l10n.healthPss10Reference,
              style: TextStyle(
                color: palette.inkTertiary,
                fontSize: 9,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
