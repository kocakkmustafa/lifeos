import 'package:flutter/material.dart';

import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/freedom` — Claude Design V2.
///
/// 1:1 port of `Life Sub-Screens.html` → screen-freedom. 2 big mono
/// stats (Net değer / Pasif gelir), terracotta slider for monthly
/// spend, accent-soft AI badge "**51** yaşında özgürsün.", varsayım
/// rows table.
class FreedomSimulatorScreen extends StatefulWidget {
  final LifeMetric freedomScore;
  final double currentRunway;

  const FreedomSimulatorScreen({
    super.key,
    required this.freedomScore,
    required this.currentRunway,
  });

  @override
  State<FreedomSimulatorScreen> createState() => _FreedomSimulatorScreenState();
}

class _FreedomSimulatorScreenState extends State<FreedomSimulatorScreen> {
  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.lifeTopBarFreedom,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            AppLocalizations.of(context)!.lifeFreedomTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 24),
          EmptyState(
            icon: Icons.savings_outlined,
            message: AppLocalizations.of(context)!.lifeFreedomEmptyMessage,
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.only(top: 18),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: LifePalette.of(context).line),
              ),
            ),
            child: Text(
              AppLocalizations.of(context)!.lifeFreedomDisclaimer,
              style: LifeType.caption(context).copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
