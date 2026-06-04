import 'package:flutter/material.dart';

import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/character/:id` — Claude Design V2.
///
/// 1:1 port of `Life Sub-Screens.html` → screen-character. Hero "Karakter
/// çiftliği." + AI line, 8.2/10 summary, 6 trait rows with name + value
/// + 4-segment track + italic Fraunces meta.
class CharacterDetailScreen extends StatelessWidget {
  final CharacterTrait trait;

  const CharacterDetailScreen({super.key, required this.trait});

  static const _traits = <(String, double, String)>[
    ('Sabır', 9.0, '"3-aylık DCA disiplinin · meditasyon serisin 12g"'),
    ('Disiplin', 8.8, '"sabah 7 kalkış serin 23g · alışkanlık tutarlılığı %82"'),
    ('Cesaret', 6.5, '"yeni öğrenme yolu yok · 4 ay statik"'),
    ('Şefkat', 8.4, '"şükran kayıtlarında \'eş\' %62 · sosyal etkileşim 8/h"'),
    ('Merak', 7.8, '"14 kitap bu yıl · 3 aktif kurs"'),
    ('Bütünlük', 8.7, '"hizalama 7.2 · sözünün arkasında durma %91"'),
  ];

  @override
  Widget build(BuildContext context) {
    final avg = _traits.map((t) => t.$2).reduce((a, b) => a + b) / _traits.length;

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.lifeTopBarCharacter,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(AppLocalizations.of(context)!.lifeCharacterTitle,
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
              '"Disiplin ve sabır son 90 günde +0.8 yükseldi. Cesaret aynı yerde — risk almıyor olabilir misin?"',
              style: LifeType.aiVoice(context).copyWith(fontSize: 16),
            ),
          ),
          const SizedBox(height: 22),
          Text(AppLocalizations.of(context)!.lifeCharacterAvgLast30d,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                avg.toStringAsFixed(1),
                style: LifeType.numLarge(context).copyWith(
                  fontSize: 36,
                  height: 1,
                ),
              ),
              const SizedBox(width: 10),
              Text('/ 10 · ${_traits.length} trait',
                  style: LifeType.caption(context).copyWith(fontSize: 12)),
            ],
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < _traits.length; i++)
            _traitRow(context, i, _traits[i], isLast: i == _traits.length - 1),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.only(top: 18),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: LifeTokens.line)),
            ),
            child: Text(
              AppLocalizations.of(context)!.lifeCharacterFooter,
              style: LifeType.caption(context).copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _traitRow(
    BuildContext context,
    int i,
    (String, double, String) t, {
    required bool isLast,
  }) {
    final (name, val, meta) = t;
    // 4 segments: on (full), semi (mid), off
    final pct = val / 10;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          top: const BorderSide(color: LifeTokens.line),
          bottom:
              isLast ? const BorderSide(color: LifeTokens.line) : BorderSide.none,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(name, style: LifeType.h2(context).copyWith(fontSize: 15)),
              Text(val.toStringAsFixed(1),
                  style: LifeType.numInline(context).copyWith(fontSize: 14)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var s = 0; s < 4; s++) ...[
                if (s > 0) const SizedBox(width: 3),
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: _segColor(pct, s),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(meta,
              style: LifeType.aiVoice(context).copyWith(
                fontSize: 11.5,
                color: LifeTokens.inkTertiary,
              )),
        ],
      ),
    );
  }

  Color _segColor(double pct, int segIndex) {
    final filled = (pct * 4).floor();
    final partial = (pct * 4) - filled;
    if (segIndex < filled) return LifeTokens.inkPrimary;
    if (segIndex == filled && partial > 0.3) return LifeTokens.inkTertiary;
    return LifeTokens.bgInset;
  }
}
