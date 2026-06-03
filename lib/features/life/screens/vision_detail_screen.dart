import 'package:flutter/material.dart';

import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/vision/:id` — Claude Design V2.
///
/// 1:1 port of `Life Sub-Screens.html` → screen-vision. "10 yıl sonra."
/// header + AI cumle, write date + edit link, notebook pad (bg-elevated
/// with ruled lines) with 4 italic Fraunces paragraphs (last 2 faded
/// for static), + prompt chips at bottom.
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
    final paras = _paragraphs();
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.lifeTopBarVision,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(_timeframeLabel(context, vision.timeframe),
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: LifeTokens.accent, width: 2),
              ),
            ),
            child: Text(
              '"Aralık 2025\'te yazdın, son 4 ayda 3 kez okudun. ${paras.length - 2} paragraf hâlâ değişmemiş."',
              style: LifeType.aiVoice(context).copyWith(fontSize: 16),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'YAZILMA · ARA 2025 · SON GÖZDEN GEÇİRME · 12 NİS 2026',
                style: LifeType.sectionLabel(context).copyWith(fontSize: 11),
              ),
              Text(AppLocalizations.of(context)!.lifeVisionEdit,
                  style: LifeType.body(context).copyWith(
                    fontSize: 13,
                    color: LifeTokens.accent,
                  )),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
            decoration: BoxDecoration(
              color: LifeTokens.bgElevated,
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
                      color: i >= 2
                          ? LifeTokens.inkSecondary
                          : LifeTokens.inkPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final p in [
                AppLocalizations.of(context)!.lifeVisionChipFamily,
                AppLocalizations.of(context)!.lifeVisionChipPlace,
                AppLocalizations.of(context)!.lifeVisionChipWork,
                AppLocalizations.of(context)!.lifeVisionChipHabit,
                AppLocalizations.of(context)!.lifeVisionChipRelationship,
              ])
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: LifeTokens.bgInset,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(p,
                      style: LifeType.aiVoice(context).copyWith(
                        fontSize: 12,
                        color: LifeTokens.inkSecondary,
                      )),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.only(top: 18),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: LifeTokens.line)),
            ),
            child: Text(
              AppLocalizations.of(context)!.lifeVisionFooter,
              style: LifeType.caption(context).copyWith(fontSize: 12),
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
    if (list.isEmpty) {
      return [
        'Sabah 6\'da kalkıyorum, kahvemi yavaş içiyorum. Telefon değil — pencere. Y. uyanmadan önce 30 dakika kendime kalıyor.',
        'Çalıştığım iş benim seçtiğim, müdürüm yok. Pazartesi sabahları korkmuyorum, hatta iple çekiyorum çünkü hafta sonu zaten çalışıyordum.',
        'Borç yok. Acil fonum 12 aylık gideri karşılıyor. Para konuşmak Y. ile gergin değil, sıkıcı.',
        'Vücudum 35 yaşında değil sanki — 40\'lı yaşların başı gibi sağlam. Spor günlük rutin, plate üzerinde sebze. Yıllık check-up arızasız.',
      ];
    }
    return list;
  }
}
