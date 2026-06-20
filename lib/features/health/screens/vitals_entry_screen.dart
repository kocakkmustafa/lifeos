import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/vitals` — Claude Design V2.
///
/// Vital signs (HRV / resting heart rate / SpO₂ / respiration) are surfaced
/// here once they are logged or synced from Apple Health / Health Connect.
/// Until then the screen shows an honest empty state — no fabricated values,
/// trends, or AI captions.
class VitalsEntryScreen extends StatelessWidget {
  const VitalsEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.healthVitalsTopBarLabel,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(l10n.healthVitalSignalsTitle,
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 22),
          EmptyState(
            icon: Icons.favorite_outline,
            message: l10n.healthVitalsEmptyMessage,
          ),
        ],
      ),
    );
  }
}
