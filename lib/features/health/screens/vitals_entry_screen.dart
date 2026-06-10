import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/vitals` — Claude Design V2.
///
/// 1:1 port of `Biology Sub-Screens.html` → screen-vitals. Hero "Yaşamsal
/// sinyaller." + italic AI line, 4 vital rows (HRV/RHR/SpO₂/Solunum)
/// each with serif name + mono big value + 7g sparkline + italic AI
/// caption (2px terracotta hairline left).
class VitalsEntryScreen extends StatelessWidget {
  const VitalsEntryScreen({super.key});

  static const _vitals = <_Vital>[
    _Vital(
      name: 'HRV',
      sub: 'kalp hızı değişkenliği · gece ort.',
      value: '52',
      unit: 'ms',
      delta: '+12 · 7g',
      deltaUp: true,
      spark: [22, 20, 24, 18, 16, 14, 12, 10, 8, 12, 10, 6, 8],
      ai:
          '"Pazartesi 12 saatlik uyku skorunla zirvedeydin — bu hafta tutarlı kalırsa baseline yükselir."',
    ),
    _Vital(
      name: 'İstirahat nabzı',
      sub: 'RHR · uyanma anı',
      value: '54',
      unit: 'bpm',
      delta: '−2 · 7g',
      deltaUp: true,
      spark: [10, 12, 8, 11, 14, 12, 16, 15, 18, 17, 20, 22, 21],
      ai:
          '"Aerobik baz iyileşiyor — son 6 hafta Z2 kardiyo verisi etkili gözüküyor."',
    ),
    _Vital(
      name: 'SpO₂',
      sub: 'oksijen satürasyonu · gece ort.',
      value: '97',
      unit: '%',
      delta: '±0 · 7g',
      deltaUp: false,
      spark: [14, 12, 16, 14, 12, 14, 12, 16, 12, 14, 12, 14, 12],
      ai: '"Sağlıklı aralıkta, stabil — endişe yok."',
    ),
    _Vital(
      name: 'Solunum',
      sub: 'dakikadaki nefes · gece ort.',
      value: '14.2',
      unit: '/dk',
      delta: '±0 · 7g',
      deltaUp: false,
      spark: [12, 14, 12, 13, 12, 14, 13, 12, 14, 13, 12, 14, 13],
      ai: '"Düzenli — uyku apnesi belirtisi yok."',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.healthVitalsTopBarLabel,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(AppLocalizations.of(context)!.healthVitalsLastUpdatedMeta,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 6),
          Text(AppLocalizations.of(context)!.healthVitalSignalsTitle,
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
              '"HRV son haftada +12, RHR -2. İyileşme penceren açılıyor — yarın yoğun antrenman uygun."',
              style: LifeType.aiVoice(context).copyWith(fontSize: 16),
            ),
          ),
          const SizedBox(height: 22),
          for (var i = 0; i < _vitals.length; i++)
            _vitalCard(context, _vitals[i], isLast: i == _vitals.length - 1),
        ],
      ),
    );
  }

  Widget _vitalCard(BuildContext context, _Vital v, {required bool isLast}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(v.name,
                        style: LifeType.h2(context).copyWith(fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(v.sub,
                        style: LifeType.caption(context).copyWith(fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(v.value,
                          style: LifeType.numLarge(context).copyWith(
                            fontSize: 28,
                            height: 1,
                          )),
                      const SizedBox(width: 4),
                      Text(v.unit,
                          style: LifeType.numCaption(context).copyWith(
                            fontSize: 12,
                            color: LifeTokens.inkTertiary,
                          )),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(v.delta,
                      style: LifeType.numCaption(context).copyWith(
                        fontSize: 11,
                        color: v.deltaUp
                            ? LifeTokens.success
                            : LifeTokens.inkTertiary,
                      )),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Sparkline(
            values: v.spark.map((e) => e.toDouble()).toList(),
            color: LifeTokens.inkPrimary,
            height: 30,
            strokeWidth: 1.4,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.only(left: 12),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: LifeTokens.accent, width: 2),
              ),
            ),
            child: Text(v.ai,
                style: LifeType.aiVoice(context).copyWith(
                  fontSize: 13.5,
                  color: LifeTokens.inkSecondary,
                )),
          ),
        ],
      ),
    );
  }
}

class _Vital {
  final String name;
  final String sub;
  final String value;
  final String unit;
  final String delta;
  final bool deltaUp;
  final List<int> spark;
  final String ai;
  const _Vital({
    required this.name,
    required this.sub,
    required this.value,
    required this.unit,
    required this.delta,
    required this.deltaUp,
    required this.spark,
    required this.ai,
  });
}
