import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/bloodwork` — Claude Design V2.
///
/// 1:1 port of `Biology Sub-Screens.html` → screen-blood. Meta caps
/// "SON TAHLİL · 14 ŞUBAT · PANEL 3", hero "Tüm marker'lar.", panel
/// tab nav (3 panels), 9 marker rows with status dot (sage/amber/danger)
/// + Fraunces name + mono ref range + italic etiket + mono value/unit
/// + delta. Bottom chips: +Panel ekle / PDF indir / Doktora paylaş.
class BloodworkScreen extends StatefulWidget {
  const BloodworkScreen({super.key});

  @override
  State<BloodworkScreen> createState() => _BloodworkScreenState();
}

class _BloodworkScreenState extends State<BloodworkScreen> {
  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.healthBloodworkTopBarLabel,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(AppLocalizations.of(context)!.healthAllMarkersTitle,
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: LifeTokens.space5),
          EmptyState(
            message: AppLocalizations.of(context)!.healthBloodworkEmpty,
            icon: Icons.science_outlined,
          ),
        ],
      ),
    );
  }
}

/// Panel detail — for now forwards to the marker list screen.
class BloodworkPanelScreen extends StatelessWidget {
  final String panelId;
  const BloodworkPanelScreen({super.key, required this.panelId});

  @override
  Widget build(BuildContext context) => const BloodworkScreen();
}
