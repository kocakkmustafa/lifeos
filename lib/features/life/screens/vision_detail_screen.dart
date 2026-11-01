import 'package:flutter/material.dart';

import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/vision/:id` — Claude Design V2.
///
/// "10 yıl sonra." header + the user's own pillar descriptions in a
/// notebook pad. When the user has not written anything yet, an honest
/// empty state prompts them to write their vision.
class VisionDetailScreen extends StatelessWidget {
  final LifeVision vision;

  const VisionDetailScreen({super.key, required this.vision});

  String _timeframeLabel(BuildContext context, VisionTimeframe t) {
    final l10n = AppLocalizations.of(context)!;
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paras = _paragraphs();
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.lifeTopBarVision,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            _timeframeLabel(context, vision.timeframe),
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 14),
          if (paras.isEmpty)
            EmptyState(
              icon: Icons.auto_stories_outlined,
              message: l10n.lifeVisionEmptyMessage,
            )
          else
            Container(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
              decoration: BoxDecoration(
                color: LifePalette.of(context).bgElevated,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < paras.length; i++) ...[
                    if (i > 0) const SizedBox(height: 18),
                    Text(
                      '"${paras[i]}"',
                      style: LifeType.aiVoice(context).copyWith(
                        fontSize: 16,
                        height: 1.7,
                        color: LifePalette.of(context).inkPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<String> _paragraphs() {
    final pillars = vision.pillarDescriptions;
    final list = <String>[];
    for (final pillar in LifeArea.values) {
      final desc = pillars[pillar];
      if (desc != null && desc.isNotEmpty) list.add(desc);
    }
    return list;
  }
}
