import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/body-measurements` — Claude Design V2.
///
/// 1:1 port of `Biology Sub-Screens.html` → screen-body. Meta "SON
/// ÖLÇÜM · BU SABAH 07:14", hero "Vücut takibi.", 4-KPI grid (Kilo/Bel/
/// Yağ%/Kas%) each with mini sparkline + mono 28px + sage delta.
/// 90g kilo trendi area chart, "SON 5 ÖLÇÜM" table.
class BodyMeasurementsScreen extends StatelessWidget {
  const BodyMeasurementsScreen({super.key});

  static const _kpis = <_Kpi>[
    _Kpi(label: 'Kilo', value: '76.4', unit: 'kg', delta: '−2.4 · 90g',
        spark: [10, 12, 11, 14, 16, 17, 18, 20, 22]),
    _Kpi(label: 'Bel', value: '82.5', unit: 'cm', delta: '−1.5 · 90g',
        spark: [8, 10, 12, 14, 15, 16, 17, 19, 21]),
    _Kpi(label: 'Yağ %', value: '18.2', unit: '%', delta: '−1.8 · 90g',
        spark: [8, 12, 11, 14, 15, 16, 17, 19, 21]),
    _Kpi(label: 'Kas %', value: '42.8', unit: '%', delta: '+1.2 · 90g',
        spark: [22, 20, 18, 17, 15, 13, 11, 10, 8]),
  ];

  static const _measurements = [
    ('13 May', '76.4 kg · %18.2 · %42.8'),
    ('06 May', '76.8 kg · %18.5 · %42.6'),
    ('29 Nis', '77.2 kg · %18.6 · %42.4'),
    ('22 Nis', '77.8 kg · %19.0 · %42.0'),
    ('15 Nis', '78.2 kg · %19.4 · %41.8'),
  ];

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.healthBodyTopBarLabel,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(AppLocalizations.of(context)!.healthBodyLastMeasurementMeta,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 6),
          Text(AppLocalizations.of(context)!.healthBodyTrackingTitle,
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
              '"Kilo 90g\'da -2.4kg, bel 1.5cm daha ince. Yağ + kas kompozisyonu sağlıklı dağılım."',
              style: LifeType.aiVoice(context).copyWith(fontSize: 16),
            ),
          ),
          const SizedBox(height: 22),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              for (final k in _kpis) _kpiCard(context, k),
            ],
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.healthWeightTrend90d,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          const Sparkline(
            values: [
              15, 18, 16, 22, 20, 28, 26, 32, 30, 38,
              42, 40, 46, 50, 48, 54, 58, 56, 60,
            ],
            color: LifeTokens.success,
            height: 80,
            strokeWidth: 1.6,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('90g önce · 78.8 kg',
                  style: LifeType.numCaption(context).copyWith(
                    fontSize: 11,
                    color: LifeTokens.inkTertiary,
                  )),
              Text('bugün · 76.4 kg',
                  style: LifeType.numCaption(context).copyWith(
                    fontSize: 11,
                    color: LifeTokens.inkPrimary,
                  )),
            ],
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.healthLast5Measurements,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 8),
          for (final m in _measurements)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: LifeTokens.line)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(m.$1,
                      style: LifeType.numCaption(context).copyWith(
                        fontSize: 12.5,
                        color: LifeTokens.inkTertiary,
                      )),
                  Text(m.$2,
                      style: LifeType.numInline(context).copyWith(fontSize: 12.5)),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: LifeTokens.bgPrimary,
                  backgroundColor: LifeTokens.accent,
                  side: const BorderSide(color: LifeTokens.accent),
                  shape: const StadiumBorder(),
                ),
                child: Text(AppLocalizations.of(context)!.healthNewMeasurementButton),
              ),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: LifeTokens.inkSecondary,
                  side: const BorderSide(color: LifeTokens.line),
                  shape: const StadiumBorder(),
                ),
                child: Text(AppLocalizations.of(context)!.healthFromSmartScale),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kpiCard(BuildContext context, _Kpi k) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k.label.toUpperCase(),
              style: LifeType.sectionLabel(context).copyWith(fontSize: 10)),
          const SizedBox(height: 6),
          Sparkline(
            values: k.spark.map((e) => e.toDouble()).toList(),
            color: LifeTokens.success,
            height: 24,
            strokeWidth: 1.4,
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(k.value,
                  style: LifeType.numLarge(context).copyWith(
                    fontSize: 28,
                    height: 1,
                  )),
              const SizedBox(width: 4),
              Text(k.unit,
                  style: LifeType.numCaption(context).copyWith(
                    fontSize: 12,
                    color: LifeTokens.inkTertiary,
                  )),
            ],
          ),
          const SizedBox(height: 4),
          Text(k.delta,
              style: LifeType.numCaption(context).copyWith(
                fontSize: 11,
                color: LifeTokens.success,
              )),
        ],
      ),
    );
  }
}

class _Kpi {
  final String label;
  final String value;
  final String unit;
  final String delta;
  final List<int> spark;
  const _Kpi({
    required this.label,
    required this.value,
    required this.unit,
    required this.delta,
    required this.spark,
  });
}
