import 'package:flutter/material.dart';

import 'package:lifeos/features/decisions/afford_panel.dart';
import 'package:lifeos/features/decisions/decision_switches.dart';
import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_detay.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/freedom` — Gümüş Erik (LIFE-UI-04).
///
/// Gerçek net değer ve birikim verisi olmadan uydurma sonuç göstermez:
/// dürüst boş durum ve yatırım tavsiyesi olmadığı notu.
class FreedomSimulatorScreen extends StatelessWidget {
  final LifeMetric freedomScore;
  final double currentRunway;

  const FreedomSimulatorScreen({
    super.key,
    required this.freedomScore,
    required this.currentRunway,
    this.affordCheck = kAffordCheck,
  });

  /// L2-224b: the person's own money records beside a price they type.
  final bool affordCheck;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    return LifeScreenScaffold(
      title: s.freedomScreenTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.lifeFreedomTitle, style: LifeType.h2(context)),
          const SizedBox(height: LifeTokens.space4),
          if (affordCheck) ...[
            const AffordPanel(),
            const SizedBox(height: LifeTokens.space4),
          ],
          LifeCard(
            child: Text(
              l10n.lifeFreedomEmptyMessage,
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).inkSecondary),
            ),
          ),
          const SizedBox(height: LifeTokens.space4),
          Text(l10n.lifeFreedomDisclaimer, style: LifeType.caption(context)),
        ],
      ),
    );
  }
}
