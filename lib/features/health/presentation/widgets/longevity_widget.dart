import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/domain/services/longevity_service.dart';
import 'package:lifeos/features/health/domain/services/cardiometabolic_risk_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Longevity Mode dashboard widget with biological age, healthspan metrics,
/// cardiometabolic risk model, and risk trajectory projections.
class LongevityWidget extends ConsumerWidget {
  const LongevityWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final longevityAsync = ref.watch(longevityResultProvider);
    final cardioRiskAsync = ref.watch(cardiometabolicRiskProvider);

    // NOTE: This card is intentionally non-navigating. A dedicated
    // `/health/longevity` detail screen does not exist yet, so the previous
    // onTap pushed a dead route (404). Re-add navigation here once that
    // screen and route are implemented.
    return GlassHealthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCardHeader(
            title: 'Longevity Mode',
            icon: Icons.hourglass_bottom_rounded,
            accentColor: Color(0xFF6B8E5A),
          ),
          const SizedBox(height: 12),

          longevityAsync.when(
            data: (result) => _LongevityContent(result: result),
            loading: () =>
                const LinearProgressIndicator(color: Color(0xFF6B8E5A)),
            error: (_, __) =>
                const Text('Error', style: TextStyle(color: Color(0xFFA84A3A))),
          ),
          const SizedBox(height: 12),

          // ASCVD-Style Cardiometabolic Risk
          cardioRiskAsync.when(
            data: (risk) => _CardioRiskBadge(risk: risk),
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),
        ],
      ),
    );
  }
}

class _LongevityContent extends StatelessWidget {
  final LongevityResult result;
  const _LongevityContent({required this.result});

  @override
  Widget build(BuildContext context) {
    final deltaColor =
        result.ageDelta < 0 ? const Color(0xFF6B8E5A) : const Color(0xFFA84A3A);
    final deltaLabel = result.ageDelta < 0
        ? '${result.ageDelta.abs().toStringAsFixed(1)} years younger'
        : '${result.ageDelta.toStringAsFixed(1)} years older';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              deltaColor.withValues(alpha: 0.1),
              Colors.transparent,
            ]),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: deltaColor.withValues(alpha: 0.15)),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Biological Age',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 10)),
                  Text(
                    result.biologicalAge.toStringAsFixed(1),
                    style: TextStyle(
                        color: deltaColor,
                        fontSize: 32,
                        fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: deltaColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(deltaLabel,
                          style: TextStyle(
                              color: deltaColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      result.longevitySummary,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 10),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ScoreTile(
                label: 'Healthspan',
                value: '${result.healthspanScore.toStringAsFixed(0)}/100',
                color: _scoreColor(result.healthspanScore),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ScoreTile(
                label: 'Cardio Risk',
                value: '${result.cardiometabolicRisk.toStringAsFixed(0)}%',
                color: result.cardiometabolicRisk > 50
                    ? const Color(0xFFA84A3A)
                    : const Color(0xFF6B8E5A),
              ),
            ),
            const SizedBox(width: 8),
            if (result.vo2maxPercentile != null)
              Expanded(
                child: _ScoreTile(
                  label: 'VO2max %ile',
                  value: '${result.vo2maxPercentile!.toStringAsFixed(0)}th',
                  color: result.vo2maxPercentile! >= 50
                      ? const Color(0xFF6B8E5A)
                      : const Color(0xFFC86B3C),
                ),
              ),
            if (result.gripStrengthPercentile != null) ...[
              const SizedBox(width: 8),
              Expanded(
                child: _ScoreTile(
                  label: 'Grip %ile',
                  value:
                      '${result.gripStrengthPercentile!.toStringAsFixed(0)}th',
                  color: result.gripStrengthPercentile! >= 50
                      ? const Color(0xFF6B8E5A)
                      : const Color(0xFFC86B3C),
                ),
              ),
            ],
          ],
        ),
        if (result.improvements.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text('Improvements',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          ...result.improvements.take(3).map((imp) => Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.arrow_right,
                        color: Color(0xFF6B8E5A), size: 14),
                    Expanded(
                      child: Text(imp,
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 10)),
                    ),
                  ],
                ),
              )),
        ],
        const SizedBox(height: 6),
        Text(
          'Trend-only / not diagnostic. Not medical advice.',
          style: TextStyle(
              color: Colors.white.withValues(alpha: 0.2),
              fontSize: 7,
              fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  Color _scoreColor(double score) {
    if (score >= 75) return const Color(0xFF6B8E5A);
    if (score >= 50) return const Color(0xFF6B8E5A);
    return const Color(0xFFC86B3C);
  }
}

class _CardioRiskBadge extends StatefulWidget {
  final CardiometabolicRiskModel risk;
  const _CardioRiskBadge({required this.risk});

  @override
  State<_CardioRiskBadge> createState() => _CardioRiskBadgeState();
}

class _CardioRiskBadgeState extends State<_CardioRiskBadge> {
  bool _showWhy = false;

  @override
  Widget build(BuildContext context) {
    final risk = widget.risk;
    final color = _riskColor(risk.category);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.favorite, color: color, size: 16),
              const SizedBox(width: 6),
              Text('Cardiometabolic Risk',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  risk.category.name.toUpperCase(),
                  style: TextStyle(
                      color: color, fontSize: 9, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () => setState(() => _showWhy = !_showWhy),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('Why?',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 9)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Risk score bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (risk.riskScore / 100).clamp(0.0, 1.0),
              backgroundColor: Colors.white.withValues(alpha: 0.05),
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Score: ${risk.riskScore.toStringAsFixed(0)}/100',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4), fontSize: 9),
              ),
              Text(
                'Confidence: ${(risk.confidence * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.3), fontSize: 8),
              ),
            ],
          ),
          if (_showWhy && risk.contributingFactors.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...risk.contributingFactors.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, color: color, size: 11),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(f,
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 9)),
                      ),
                    ],
                  ),
                )),
          ],
          const SizedBox(height: 4),
          Text(
            risk.disclaimer,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.2),
                fontSize: 7,
                fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Color _riskColor(CardiometabolicRiskCategory cat) {
    switch (cat) {
      case CardiometabolicRiskCategory.low:
        return const Color(0xFF6B8E5A);
      case CardiometabolicRiskCategory.moderate:
        return const Color(0xFFB88A3E);
      case CardiometabolicRiskCategory.elevated:
        return const Color(0xFFA84A3A);
    }
  }
}

class _ScoreTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _ScoreTile(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4), fontSize: 9)),
        ],
      ),
    );
  }
}
