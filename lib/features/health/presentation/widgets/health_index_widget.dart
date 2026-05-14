import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/unified_health_index_engine.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/explanation_builder.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';
import 'package:lifeos/features/health/presentation/widgets/activity_ring_widget.dart';

/// v2 Health Index widget based on UnifiedHealthIndexEngine.
class HealthIndexWidget extends ConsumerWidget {
  const HealthIndexWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uhiAsync = ref.watch(uhiV2Provider);
    final profile = ref.watch(healthGoalProfileProvider);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E24), // Solid dark grey
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 220),
        child: uhiAsync.when(
          data: (result) => _buildContent(context, ref, result, profile),
          loading: () => const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: Color(0xFF6B8E5A)),
                SizedBox(height: 8),
                Text('UHI Loading...', style: TextStyle(color: Color(0xFF8A887F))),
              ],
            ),
          ),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Unable to calculate health index: $e',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFA84A3A), fontSize: 13),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, UHIv2Result result,
      HealthGoalProfile profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header
        Row(
          children: [
            const GlassCardHeader(
              title: 'Health Index',
              icon: Icons.favorite_border,
              accentColor: Color(0xFF6B8E5A),
            ),
            const Spacer(),
            _ProfileDropdown(
              current: profile,
              onChanged: (p) =>
                  ref.read(healthGoalProfileProvider.notifier).state = p,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Score area - Interactive
        InkWell(
          onTap: () => context.push('/health/score-detail', extra: result),
          borderRadius: BorderRadius.circular(12),
          child: _ScoreBanner(result: result),
        ),
        const SizedBox(height: 14),

        // Modifiers
        if (result.strainModifier.abs() > 0.3 ||
            result.autonomicModifier.abs() > 0.3)
          _ModifiersStrip(result: result),

        const SizedBox(height: 14),

        // Rings + Legend. Ring has FIXED constraints; no hover, no state mutation.
        Row(
          children: [
            SizedBox(
              width: 160,
              height: 160,
              child: result.subScores.isNotEmpty
                  ? ActivityRingWidget(
                      ringValues: _buildRingValues(result),
                      colors: _ringColors,
                    )
                  : const Center(
                      child: Icon(Icons.blur_on, color: Colors.white24),
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _RingsLegend(result: result),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Actions
        _ExplainSection(result: result),
      ],
    );
  }

  static List<double> _buildRingValues(UHIv2Result result) {
    return HealthDimension.values.map((dim) {
      final adjusted = result.adjustedSubScores[dim];
      return safeRingValue(adjusted != null ? adjusted / 100.0 : null);
    }).toList();
  }

  static const List<Color> _ringColors = [
    Color(0xFFA84A3A),
    Color(0xFFC86B3C),
    Color(0xFF5A6B8E),
    Color(0xFF6B8E5A),
    Color(0xFF8E6BA0),
    Color(0xFF6B8E5A),
  ];

  static Color _dimensionColor(HealthDimension dim) {
    switch (dim) {
      case HealthDimension.fitness:
        return const Color(0xFFA84A3A);
      case HealthDimension.strength:
        return const Color(0xFFC86B3C);
      case HealthDimension.sleep:
        return const Color(0xFF5A6B8E);
      case HealthDimension.nutrition:
        return const Color(0xFF6B8E5A);
      case HealthDimension.stress:
        return const Color(0xFF8E6BA0);
      case HealthDimension.cardiometabolic:
        return const Color(0xFF6B8E5A);
    }
  }

  static String _dimensionLabel(HealthDimension dim) {
    switch (dim) {
      case HealthDimension.fitness:
        return 'Fitness';
      case HealthDimension.strength:
        return 'Strength';
      case HealthDimension.sleep:
        return 'Sleep';
      case HealthDimension.nutrition:
        return 'Nutrition';
      case HealthDimension.stress:
        return 'Stress';
      case HealthDimension.cardiometabolic:
        return 'Cardio';
    }
  }
}

Color _indexColor(double index) {
  if (index >= 80) return const Color(0xFF6B8E5A);
  if (index >= 60) return const Color(0xFF6B8E5A);
  if (index >= 40) return const Color(0xFFC86B3C);
  return const Color(0xFFA84A3A);
}

class _ScoreBanner extends StatelessWidget {
  final UHIv2Result result;
  const _ScoreBanner({required this.result});

  @override
  Widget build(BuildContext context) {
    final color = _indexColor(result.totalScore);
    final confPct = (result.totalConfidence * 100).toStringAsFixed(0);
    final explain = result.explanation;
    final summaryLine = explain.positiveContributors.isNotEmpty
        ? 'Strongest: ${explain.positiveContributors.first.dimension.name}'
        : explain.negativeContributors.isNotEmpty
            ? 'Focus: ${explain.negativeContributors.first.dimension.name}'
            : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.15), Colors.transparent],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Text(
            result.totalScore.isFinite
                ? result.totalScore.toStringAsFixed(0)
                : '—',
            style: TextStyle(
              color: color,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 4),
          Text('/100',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4), fontSize: 14)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Confidence: $confPct%',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 10),
                    ),
                    const SizedBox(width: 6),
                    _ConfidenceIndicator(confidence: result.totalConfidence),
                  ],
                ),
                if (summaryLine.isNotEmpty)
                  Text(
                    summaryLine,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfidenceIndicator extends StatelessWidget {
  final double confidence;
  const _ConfidenceIndicator({required this.confidence});

  @override
  Widget build(BuildContext context) {
    final color = confidence >= 0.7
        ? const Color(0xFF6B8E5A)
        : confidence >= 0.4
            ? const Color(0xFFB88A3E)
            : const Color(0xFFA84A3A);
    return Container(
      width: 30,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(2),
      ),
      child: FractionallySizedBox(
        widthFactor: confidence.clamp(0, 1),
        alignment: Alignment.centerLeft,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

class _ModifiersStrip extends StatelessWidget {
  final UHIv2Result result;
  const _ModifiersStrip({required this.result});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          if (result.strainModifier.abs() > 0.3) ...[
            _ModChip(
              label: 'Strain',
              value: result.strainModifier,
              icon: Icons.speed,
            ),
            const SizedBox(width: 6),
          ],
          if (result.autonomicModifier.abs() > 0.3)
            _ModChip(
              label: 'Balance',
              value: result.autonomicModifier,
              icon: Icons.balance,
            ),
        ],
      ),
    );
  }
}

class _ModChip extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;
  const _ModChip(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final isNeg = value < 0;
    final color = isNeg ? const Color(0xFFB88A3E) : const Color(0xFF6B8E5A);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 11),
          const SizedBox(width: 3),
          Text(
            '$label ${isNeg ? "" : "+"}${value.toStringAsFixed(1)}',
            style: TextStyle(
                color: color, fontSize: 9, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _ProfileDropdown extends StatelessWidget {
  final HealthGoalProfile current;
  final ValueChanged<HealthGoalProfile> onChanged;

  const _ProfileDropdown({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF6B8E5A).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF6B8E5A).withValues(alpha: 0.2)),
      ),
      child: DropdownButton<HealthGoalProfile>(
        value: current,
        dropdownColor: const Color(0xFF1E1E24),
        underline: const SizedBox(),
        isDense: true,
        style: const TextStyle(
            color: Color(0xFF6B8E5A),
            fontSize: 11,
            fontWeight: FontWeight.w600),
        items: HealthGoalProfile.values.map((p) {
          return DropdownMenuItem(value: p, child: Text(p.label));
        }).toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}

class _RingsLegend extends StatelessWidget {
  final UHIv2Result result;
  const _RingsLegend({required this.result});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: HealthDimension.values.map((dim) {
        final sub = result.subScores[dim];
        final adjusted = result.adjustedSubScores[dim];
        final weight = result.appliedWeights[dim];
        final isExcluded =
            result.explanation.dataQuality.missingComponents.containsKey(dim);

        return _LegendRow(
          HealthIndexWidget._dimensionColor(dim),
          HealthIndexWidget._dimensionLabel(dim),
          adjusted ?? 0,
          rawScore: sub?.value,
          weight: weight,
          confidence: sub?.confidence,
          guidelineRef: sub?.guidelineRef ?? '',
          isExcluded: isExcluded,
        );
      }).toList(),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final double score;
  final double? rawScore;
  final double? weight;
  final double? confidence;
  final String guidelineRef;
  final bool isExcluded;

  const _LegendRow(
    this.color,
    this.label,
    this.score, {
    this.rawScore,
    this.weight,
    this.confidence,
    this.guidelineRef = '',
    this.isExcluded = false,
  });

  @override
  Widget build(BuildContext context) {
    final dimColor = isExcluded ? Colors.white.withValues(alpha: 0.15) : color;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(
              width: 8,
              height: 8,
              decoration:
                  BoxDecoration(color: dimColor, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              isExcluded ? '$label —' : label,
              style: TextStyle(
                  color: isExcluded
                      ? Colors.white.withValues(alpha: 0.25)
                      : Colors.white.withValues(alpha: 0.6),
                  fontSize: 11),
            ),
          ),
          if (weight != null && !isExcluded)
            Text(
              '${((weight ?? 0) * 100).toStringAsFixed(0)}%w ',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3), fontSize: 9),
            ),
          if (confidence != null && !isExcluded)
            _ConfidenceIndicator(confidence: confidence ?? 0),
          const SizedBox(width: 4),
          Text(
            isExcluded
                ? '—'
                : (score.isFinite ? score.toStringAsFixed(0) : '?'),
            style: TextStyle(
                color: dimColor, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _ExplainSection extends StatefulWidget {
  final UHIv2Result result;
  const _ExplainSection({required this.result});

  @override
  State<_ExplainSection> createState() => _ExplainSectionState();
}

class _ExplainSectionState extends State<_ExplainSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  color: const Color(0xFF8A887F),
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  _expanded ? 'Hide Details' : 'How Calculated?',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        if (_expanded) ...[
          const SizedBox(height: 10),

          // Per-component breakdown
          ...widget.result.subScores.entries.map((entry) {
            final dim = entry.key;
            final sub = entry.value;
            final adjusted = widget.result.adjustedSubScores[dim];
            final dimColor = HealthIndexWidget._dimensionColor(dim);
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: dimColor.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        HealthIndexWidget._dimensionLabel(dim),
                        style: TextStyle(
                          color: dimColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      if (adjusted != null && adjusted != sub.value)
                        Text(
                          '${sub.value.toStringAsFixed(0)}→',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.3),
                              fontSize: 10),
                        ),
                      Text(
                        '${(adjusted ?? sub.value).toStringAsFixed(0)}/100',
                        style: TextStyle(
                          color: dimColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _ConfidenceBadge(confidence: sub.confidence),
                    ],
                  ),
                  if (sub.guidelineRef.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      sub.guidelineRef,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 9,
                          fontStyle: FontStyle.italic),
                    ),
                  ],
                  ...sub.explain.map((e) => Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          '  $e',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 10),
                        ),
                      )),
                ],
              ),
            );
          }),

          // Trend modifiers
          if (widget.result.explanation.trendNotes.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Trend Modifiers',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  ...widget.result.explanation.trendNotes.map((n) => Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(n,
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.4),
                                fontSize: 10)),
                      )),
                ],
              ),
            ),

          // Data quality
          _DataQualityCard(quality: widget.result.explanation.dataQuality),

          // Action suggestions
          if (widget.result.explanation.actionSuggestions.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF6B8E5A).withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Suggested Actions',
                      style: TextStyle(
                          color: const Color(0xFF6B8E5A).withValues(alpha: 0.8),
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  ...widget.result.explanation.actionSuggestions
                      .map((a) => Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.arrow_right,
                                    color: Color(0xFF6B8E5A), size: 14),
                                Expanded(
                                  child: Text(a,
                                      style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.5),
                                          fontSize: 10)),
                                ),
                              ],
                            ),
                          )),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _ConfidenceBadge extends StatelessWidget {
  final double confidence;
  const _ConfidenceBadge({required this.confidence});

  @override
  Widget build(BuildContext context) {
    final pct = (confidence * 100).toStringAsFixed(0);
    final color = confidence >= 0.7
        ? const Color(0xFF6B8E5A)
        : confidence >= 0.4
            ? const Color(0xFFB88A3E)
            : const Color(0xFFA84A3A);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text('$pct%',
          style: TextStyle(
              color: color, fontSize: 8, fontWeight: FontWeight.w600)),
    );
  }
}

class _DataQualityCard extends StatelessWidget {
  final DataQualitySummary quality;
  const _DataQualityCard({required this.quality});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Data Quality',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
              const Spacer(),
              Text(
                '${quality.activeDimensions}/${quality.totalDimensions} dimensions',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.35), fontSize: 9),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: quality.averageConfidence.clamp(0, 1),
              backgroundColor: Colors.white.withValues(alpha: 0.05),
              valueColor: AlwaysStoppedAnimation(
                quality.averageConfidence >= 0.7
                    ? const Color(0xFF6B8E5A)
                    : quality.averageConfidence >= 0.4
                        ? const Color(0xFFB88A3E)
                        : const Color(0xFFA84A3A),
              ),
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Avg confidence: ${(quality.averageConfidence * 100).toStringAsFixed(0)}%',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.3), fontSize: 9),
          ),
          if (quality.missingComponents.isNotEmpty) ...[
            const SizedBox(height: 4),
            ...quality.missingComponents.entries.map((e) => Text(
                  '${e.key.name}: ${e.value}',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.25), fontSize: 8),
                )),
          ],
        ],
      ),
    );
  }
}
