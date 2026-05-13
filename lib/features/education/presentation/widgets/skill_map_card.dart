import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/shared/design/tokens.dart';

class SkillMapCard extends ConsumerWidget {
  const SkillMapCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skillsAsync = ref.watch(skillMetricsProvider);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.line),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.radar,
                      color: LifeTokens.inkSecondary, size: 18),
                  const SizedBox(width: 8),
                  Text('YETKİNLİK RADARI',
                      style: LifeType.sectionLabel(context)),
                ],
              ),
              InkWell(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: LifeTokens.bgPrimary,
                      title: Text('Yetkinlik Radarı',
                          style: LifeType.h2(ctx)),
                      content: Text(
                        'Puanlar, takip ettiğin tüm konulardaki etkinlik zorluğu, '
                        'tutarlılık ve odak disiplinine dayanır. Tarihsel trendler '
                        'gelecek güncellemede gelecek.',
                        style: LifeType.caption(ctx),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text('Tamam',
                              style: LifeType.body(ctx).copyWith(
                                  color: LifeTokens.accent)),
                        ),
                      ],
                    ),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.info_outline,
                      color: LifeTokens.inkSecondary, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: skillsAsync.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: LifeTokens.accent)),
              error: (e, s) => Center(
                  child: Text('Hata: $e',
                      style: LifeType.body(context)
                          .copyWith(color: LifeTokens.danger))),
              data: (skills) {
                if (skills.isEmpty) {
                  return Center(
                      child: Text('Henüz yetkinlik analizi yok.',
                          style: LifeType.caption(context)));
                }
                return RadarChart(
                  RadarChartData(
                    dataSets: [
                      RadarDataSet(
                        fillColor:
                            LifeTokens.accent.withValues(alpha: 0.2),
                        borderColor: LifeTokens.accent,
                        entryRadius: 2,
                        dataEntries: skills
                            .map((s) => RadarEntry(value: s.score))
                            .toList(),
                        borderWidth: 2,
                      ),
                    ],
                    radarBackgroundColor: Colors.transparent,
                    borderData: FlBorderData(show: false),
                    radarBorderData: const BorderSide(
                        color: Colors.transparent),
                    titlePositionPercentageOffset: 0.2,
                    titleTextStyle: LifeType.caption(context).copyWith(
                        color: LifeTokens.inkSecondary, fontSize: 10),
                    getTitle: (index, angle) {
                      if (index >= skills.length) {
                        return const RadarChartTitle(text: '');
                      }
                      return RadarChartTitle(
                          text: skills[index].skillName);
                    },
                    tickCount: 1,
                    ticksTextStyle:
                        const TextStyle(color: Colors.transparent),
                    gridBorderData: const BorderSide(
                        color: LifeTokens.line, width: 1),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Etkinlik zorluğu, tutarlılık ve odak temelinde.',
            style: LifeType.caption(context).copyWith(
                color: LifeTokens.inkTertiary,
                fontStyle: FontStyle.italic,
                fontSize: 11),
          ),
        ],
      ),
    );
  }
}
