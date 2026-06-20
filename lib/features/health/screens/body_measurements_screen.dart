import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/body-measurements` — body measurement tracking.
///
/// Honest empty-state until the user records real measurements.
class BodyMeasurementsScreen extends StatelessWidget {
  const BodyMeasurementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.healthBodyTopBarLabel,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(l10n.healthBodyTrackingTitle,
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: LifeTokens.space5),
          EmptyState(
            icon: Icons.monitor_weight_outlined,
            message: l10n.healthBodyMeasurementsEmpty,
          ),
        ],
      ),
    );
  }
}
