import 'package:flutter/material.dart';

import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_detay.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/vision/:id` — Gümüş Erik (LIFE-UI-04, tuval Yasam7).
///
/// Ufuk başlığı + kullanıcının kendi yazdığı alan açıklamaları. Yazma ve
/// değiştirme sohbette yapılır.
class VisionDetailScreen extends StatelessWidget {
  final LifeVision vision;

  const VisionDetailScreen({super.key, required this.vision});

  String _timeframeLabel(AppLocalizations l10n, VisionTimeframe t) {
    switch (t) {
      case VisionTimeframe.year1:
        return l10n.lifeVisionYear1;
      case VisionTimeframe.year3:
        return l10n.lifeVisionYear3;
      case VisionTimeframe.year5:
        return l10n.lifeVisionYear5;
      case VisionTimeframe.year10:
        return l10n.lifeVisionYear10;
    }
  }

  String _areaLabel(LifeStrings s, LifeArea a) => switch (a) {
    LifeArea.health => s.areaHealth,
    LifeArea.wealth => s.areaWealth,
    LifeArea.relationships => s.areaRelationships,
    LifeArea.growth => s.areaGrowth,
    LifeArea.contribution => s.areaContribution,
    LifeArea.lifestyle => s.areaLifestyle,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final pal = LifePalette.of(context);
    final entries = <MapEntry<LifeArea, String>>[
      for (final area in LifeArea.values)
        if ((vision.pillarDescriptions[area] ?? '').isNotEmpty)
          MapEntry(area, vision.pillarDescriptions[area]!),
    ];
    return LifeScreenScaffold(
      title: s.visionScreenTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(
            _timeframeLabel(l10n, vision.timeframe),
            style: LifeType.h2(context),
          ),
          const SizedBox(height: LifeTokens.space4),
          if (entries.isEmpty)
            LifeCard(
              child: Text(
                s.visionEmpty,
                style: LifeType.body(context).copyWith(color: pal.inkSecondary),
              ),
            )
          else
            for (final e in entries) ...[
              LifeCard(
                title: _areaLabel(s, e.key),
                child: Text(e.value, style: LifeType.body(context)),
              ),
              const SizedBox(height: LifeTokens.space3),
            ],
          const SizedBox(height: LifeTokens.space2),
          LifeChatLink(label: entries.isEmpty ? s.chatAdd : s.chatChange),
        ],
      ),
    );
  }
}
