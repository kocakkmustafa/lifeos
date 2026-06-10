import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// `/education/analytics` — Claude Design V2.
///
/// 1:1 port of `Education Sub-Screens.html` → screen-analytics. 3 KPI
/// (Toplam · Streak · Odak %), 30-day heatmap (15×2 grid, 5 grayscale
/// levels + accent today outline), 24-bar hour-of-day histogram with
/// peak hours inked, italic AI peak/quiet line, 5-subject distribution.
class EducationAnalyticsScreen extends ConsumerWidget {
  const EducationAnalyticsScreen({super.key});

  // Sample 30-day heatmap levels (0-4) — keeps mock parity with HTML
  static const _heatmap = <int>[
    2, 3, 1, 3, 2, 0, 0,
    3, 4, 2, 3, 3, 1, 0,
    3, 4, 4, 3, 4, 1, 0,
    4, 4, 3, 4, 3, 2, 1,
    3, 0,
  ];

  static const _hod = [
    4, 2, 0, 0, 0, 0, 8, 38, 72, 95, 88, 64, 28, 44, 62, 56, 40, 32, 50, 36, 24, 18, 8, 4
  ];

  static const _subjects = [
    ('System Design', 28, 0.39),
    ('Rust', 18, 0.25),
    ('İngilizce · Anki', 14, 0.19),
    ('Algoritma · LC', 8, 0.11),
    ('Diğer', 4, 0.06),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.educationAnalyticsAppBar,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(AppLocalizations.of(context)!.educationAnalyticsSubtitle,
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
              '"Tutarlılığın iyi · 23 gün üst üste. Cumartesileri boş bırakman bilinçliyse iyi, değilse oraya bir oturum yerleştirelim."',
              style: LifeType.aiVoice(context).copyWith(fontSize: 16),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(child: _Kpi(l: AppLocalizations.of(context)!.educationAnalyticsKpiTotalHours, v: '72', u: 'sa', d: '+11sa · vs 30g')),
              Expanded(child: _Kpi(l: AppLocalizations.of(context)!.educationAnalyticsKpiStreak, v: '23', u: 'gün', d: 'en uzun')),
              Expanded(child: _Kpi(l: AppLocalizations.of(context)!.educationAnalyticsKpiFocusPercent, v: '82', u: '%', d: '+6 puan')),
            ],
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.educationAnalyticsDailyHours,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 15,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
            children: [
              for (var i = 0; i < _heatmap.length; i++)
                Container(
                  decoration: BoxDecoration(
                    color: _heatColor(_heatmap[i]),
                    borderRadius: BorderRadius.circular(2),
                    border: i == _heatmap.length - 2
                        ? Border.all(color: LifeTokens.accent, width: 1.5)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: LifeTokens.space2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('14 Nis',
                  style: LifeType.numCaption(context).copyWith(
                    fontSize: 10.5,
                    color: LifeTokens.inkTertiary,
                  )),
              Wrap(
                spacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(AppLocalizations.of(context)!.educationAnalyticsLegendLow,
                      style: LifeType.numCaption(context).copyWith(
                        fontSize: 10.5,
                        color: LifeTokens.inkTertiary,
                      )),
                  for (var lvl = 0; lvl <= 4; lvl++)
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _heatColor(lvl),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  Text(AppLocalizations.of(context)!.educationAnalyticsLegendHigh,
                      style: LifeType.numCaption(context).copyWith(
                        fontSize: 10.5,
                        color: LifeTokens.inkTertiary,
                      )),
                ],
              ),
              Text(AppLocalizations.of(context)!.educationAnalyticsLegendToday,
                  style: LifeType.numCaption(context).copyWith(
                    fontSize: 10.5,
                    color: LifeTokens.inkTertiary,
                  )),
            ],
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.educationAnalyticsFocusByHour,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          SizedBox(
            height: 64,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < _hod.length; i++) ...[
                  if (i > 0) const SizedBox(width: 2),
                  Expanded(
                    child: Container(
                      height: 64 * (_hod[i] / 100),
                      decoration: BoxDecoration(
                        color: _hod[i] >= 80
                            ? LifeTokens.inkPrimary
                            : LifeTokens.bgInset,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final h in const ['00', '06', '12', '18', '24'])
                  Text(h,
                      style: LifeType.numCaption(context).copyWith(
                        fontSize: 10,
                        color: LifeTokens.inkTertiary,
                      )),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '"Zirve · 09:00 – 11:00. İkincil pencere · 14:00 – 16:00. 21\'den sonra düşüş — telefon değil yorgunluk."',
            style: LifeType.aiVoice(context).copyWith(
              fontSize: 13.5,
              color: LifeTokens.inkSecondary,
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.educationAnalyticsSubjectDistribution, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          for (final s in _subjects) _subjectRow(context, s),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.only(top: 18),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: LifeTokens.line)),
            ),
            child: Text(
              AppLocalizations.of(context)!.educationAnalyticsFootnote,
              style: LifeType.caption(context).copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Color _heatColor(int level) {
    switch (level) {
      case 0:
        return LifeTokens.bgInset;
      case 1:
        return const Color(0xFFDEDBD2);
      case 2:
        return const Color(0xFFBFB7A3);
      case 3:
        return const Color(0xFF8E8773);
      case 4:
        return LifeTokens.inkPrimary;
    }
    return LifeTokens.bgInset;
  }

  Widget _subjectRow(BuildContext context, (String, int, double) s) {
    final (name, hours, pct) = s;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: LifeTokens.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(name, style: LifeType.h2(context).copyWith(fontSize: 14)),
              Text('${hours}sa · %${(pct * 100).round()}',
                  style: LifeType.numCaption(context).copyWith(
                    fontSize: 12,
                    color: LifeTokens.inkSecondary,
                  )),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: SizedBox(
              height: 3,
              child: Stack(
                children: [
                  Container(color: LifeTokens.bgInset),
                  FractionallySizedBox(
                    widthFactor: pct,
                    child: Container(color: LifeTokens.domainEducation),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  final String l;
  final String v;
  final String u;
  final String d;
  const _Kpi({required this.l, required this.v, required this.u, required this.d});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.toUpperCase(),
            style: LifeType.sectionLabel(context).copyWith(fontSize: 10)),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(v,
                style: LifeType.numLarge(context).copyWith(
                  fontSize: 28,
                  height: 1,
                )),
            const SizedBox(width: 3),
            Text(u,
                style: LifeType.numCaption(context).copyWith(
                  fontSize: 13,
                  color: LifeTokens.inkTertiary,
                )),
          ],
        ),
        const SizedBox(height: 4),
        Text(d,
            style: LifeType.numCaption(context).copyWith(
              fontSize: 11,
              color: LifeTokens.success,
            )),
      ],
    );
  }
}
