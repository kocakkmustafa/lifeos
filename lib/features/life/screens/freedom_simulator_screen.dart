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
  double _monthlySpend = 18000;

  double get _freedomAge {
    // Toy FIRE math: target capital = monthly * 12 * 25 (SWR 4%)
    // current capital growing at 7.5% real, contribution _monthlySpend
    const currentCapital = 487350.0;
    const monthlyContribution = 18000.0;
    final target = _monthlySpend * 12 * 25;
    if (currentCapital >= target) return 35;
    final years = ((target - currentCapital) /
            (monthlyContribution * 12 + currentCapital * 0.075))
        .clamp(1.0, 40.0);
    return (35 + years).clamp(35.0, 75.0);
  }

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
          Text(AppLocalizations.of(context)!.lifeFreedomTitle,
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
              AppLocalizations.of(context)!
                  .lifeFreedomAgeQuote(_freedomAge.round()),
              style: LifeType.aiVoice(context).copyWith(fontSize: 16),
            ),
          ),
          const SizedBox(height: 24),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 18,
            childAspectRatio: 1.6,
            children: [
              _bigStat(context, AppLocalizations.of(context)!.lifeFreedomNetWorth,
                  '₺487.350', '+%2.7 · 30g'),
              _bigStat(
                  context,
                  AppLocalizations.of(context)!.lifeFreedomPassiveIncome,
                  '₺3.840',
                  AppLocalizations.of(context)!.lifeFreedomPassiveIncomeDelta),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            AppLocalizations.of(context)!.lifeFreedomMonthlySpendLabel,
            style: LifeType.body(context).copyWith(fontSize: 13, color: LifeTokens.inkSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: LifeTokens.inkPrimary,
                    inactiveTrackColor: LifeTokens.bgInset,
                    thumbColor: LifeTokens.bgPrimary,
                    overlayColor:
                        LifeTokens.inkPrimary.withValues(alpha: 0.1),
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 8,
                    ),
                  ),
                  child: Slider(
                    value: _monthlySpend,
                    min: 6000,
                    max: 54000,
                    divisions: 24,
                    onChanged: (v) => setState(() => _monthlySpend = v),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '₺${(_monthlySpend / 1000).round()}K',
                style: LifeType.numInline(context).copyWith(fontSize: 18),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(top: 4, left: 8, right: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('₺6K',
                    style: TextStyle(
                        fontSize: 10.5,
                        color: LifeTokens.inkTertiary,
                        fontFamily: 'JetBrainsMono')),
                Text('₺18K',
                    style: TextStyle(
                        fontSize: 10.5, color: LifeTokens.inkTertiary)),
                Text('₺30K',
                    style: TextStyle(
                        fontSize: 10.5, color: LifeTokens.inkTertiary)),
                Text('₺42K',
                    style: TextStyle(
                        fontSize: 10.5, color: LifeTokens.inkTertiary)),
                Text('₺54K',
                    style: TextStyle(
                        fontSize: 10.5, color: LifeTokens.inkTertiary)),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
            decoration: BoxDecoration(
              color: LifeTokens.accentSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    style: LifeType.aiVoice(context).copyWith(
                      fontSize: 17,
                      color: LifeTokens.inkPrimary,
                    ),
                    children: [
                      const TextSpan(text: '"'),
                      TextSpan(
                        text: _freedomAge.round().toString(),
                        style: LifeType.numLarge(context).copyWith(
                          fontSize: 22,
                          fontStyle: FontStyle.normal,
                        ),
                      ),
                      const TextSpan(text: ' yaşında özgürsün."'),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!
                      .lifeFreedomYearsSwr((_freedomAge - 35).round()),
                  style: LifeType.body(context).copyWith(
                    fontSize: 12.5,
                    color: LifeTokens.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.lifeFreedomAssumptions,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 8),
          _row(context, AppLocalizations.of(context)!.lifeFreedomAssumptionMonthlyDca,
              '₺${(_monthlySpend).toStringAsFixed(0)}'),
          _row(context,
              AppLocalizations.of(context)!.lifeFreedomAssumptionExpectedReturn,
              '%7.5 reel'),
          _row(context, AppLocalizations.of(context)!.lifeFreedomAssumptionInflation,
              '%4.0'),
          _row(context,
              AppLocalizations.of(context)!.lifeFreedomAssumptionSafeWithdrawal,
              '%4.0'),
          _row(
            context,
            AppLocalizations.of(context)!.lifeFreedomAssumptionTargetCapital,
            '₺${(_monthlySpend * 12 * 25 / 1000000).toStringAsFixed(1)}M',
            isLast: true,
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.only(top: 18),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: LifeTokens.line)),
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

  Widget _bigStat(BuildContext context, String label, String value, String delta) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label.toUpperCase(),
            style: LifeType.sectionLabel(context)),
        const SizedBox(height: 6),
        Text(value,
            style: LifeType.numLarge(context).copyWith(fontSize: 32, height: 1)),
        const SizedBox(height: 4),
        Text(delta,
            style: LifeType.numCaption(context).copyWith(
              fontSize: 11,
              color: LifeTokens.inkSecondary,
            )),
      ],
    );
  }

  Widget _row(BuildContext context, String k, String v, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: Border(
          top: const BorderSide(color: LifeTokens.line),
          bottom: isLast
              ? const BorderSide(color: LifeTokens.line)
              : BorderSide.none,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k,
              style: LifeType.body(context).copyWith(
                fontSize: 13,
                color: LifeTokens.inkSecondary,
              )),
          Text(v, style: LifeType.numInline(context).copyWith(fontSize: 13)),
        ],
      ),
    );
  }
}
