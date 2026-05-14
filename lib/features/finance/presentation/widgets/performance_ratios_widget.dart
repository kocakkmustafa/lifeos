import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/domain/services/finance_projection_service.dart';
import 'package:lifeos/features/finance/providers/finance_advanced_providers.dart';

/// Risk-Adjusted Performance Panel — Sharpe, Sortino, Calmar, Information Ratio.
class PerformanceRatiosWidget extends ConsumerWidget {
  const PerformanceRatiosWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ratiosAsync = ref.watch(performanceRatiosProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14161A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: ratiosAsync.when(
        data: (ratios) => _buildContent(ratios),
        loading: () => const SizedBox(
          height: 100,
          child: Center(
            child: CircularProgressIndicator(
                color: Color(0xFFE2DFD7), strokeWidth: 2),
          ),
        ),
        error: (e, _) => Text('Error: $e',
            style: const TextStyle(color: Color(0xFFA84A3A), fontSize: 10)),
      ),
    );
  }

  Widget _buildContent(PerformanceRatios ratios) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'PERFORMANCE QUALITY',
              style: TextStyle(
                color: Color(0xFF8A887F),
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            _QualityBadge(label: ratios.sharpeLabel),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _RatioTile(
                title: 'Sharpe',
                value: ratios.sharpeRatio,
                color: _sharpeColor(ratios.sharpeRatio),
                subtitle: '(Rp−Rf)/σ',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _RatioTile(
                title: 'Sortino',
                value: ratios.sortinoRatio,
                color: _sharpeColor(ratios.sortinoRatio),
                subtitle: '(Rp−Rf)/DD',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _RatioTile(
                title: 'Calmar',
                value: ratios.calmarRatio,
                color: _sharpeColor(ratios.calmarRatio),
                subtitle: 'Ret/MDD',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _RatioTile(
                title: 'Info',
                value: ratios.informationRatio,
                color: const Color(0xFF5A6B8E),
                subtitle: 'α/TE',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Extended metrics row
        Row(
          children: [
            Expanded(
              child: _RatioTile(
                title: 'TWR',
                value: ratios.timeWeightedReturn * 100,
                color: const Color(0xFF6B8E5A),
                subtitle: 'Time-Wtd',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _RatioTile(
                title: 'MWR/IRR',
                value: ratios.moneyWeightedReturn * 100,
                color: const Color(0xFF8E6BA0),
                subtitle: 'Money-Wtd',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _RatioTile(
                title: 'R.Sharpe',
                value: ratios.rollingSharpe12M,
                color: _sharpeColor(ratios.rollingSharpe12M),
                subtitle: '12M Roll',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _RatioTile(
                title: 'R.Vol',
                value: ratios.rollingVolatility12M * 100,
                color: const Color(0xFFC86B3C),
                subtitle: '12M Roll',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(Icons.analytics_outlined,
                  color: _sharpeColor(ratios.sharpeRatio), size: 14),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _interpretation(ratios),
                  style: const TextStyle(color: Color(0xFF8A887F), fontSize: 10),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _sharpeColor(double v) {
    if (v >= 2) return const Color(0xFF6B8E5A);
    if (v >= 1) return const Color(0xFF6B8E5A);
    if (v >= 0.5) return const Color(0xFFC86B3C);
    return const Color(0xFFA84A3A);
  }

  String _interpretation(PerformanceRatios r) {
    if (r.sharpeRatio >= 2) {
      return 'Excellent risk-adjusted returns. Portfolio outperforming on quality metrics.';
    } else if (r.sharpeRatio >= 1) {
      return 'Good performance quality. Returns justify the risk taken.';
    } else if (r.sharpeRatio >= 0.5) {
      return 'Average performance. Consider optimizing risk-return trade-off.';
    }
    return 'Low risk-adjusted returns. Portfolio risk exceeds reward — review allocation.';
  }
}

class _QualityBadge extends StatelessWidget {
  final String label;
  const _QualityBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    final color = label == 'Excellent'
        ? const Color(0xFF6B8E5A)
        : label == 'Good'
            ? const Color(0xFF6B8E5A)
            : label == 'Average'
                ? const Color(0xFFC86B3C)
                : const Color(0xFFA84A3A);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 10)),
    );
  }
}

class _RatioTile extends StatelessWidget {
  final String title;
  final double value;
  final Color color;
  final String subtitle;

  const _RatioTile({
    required this.title,
    required this.value,
    required this.color,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(title,
              style: const TextStyle(color: Colors.white30, fontSize: 9),
              maxLines: 1),
          const SizedBox(height: 4),
          Text(
            value.toStringAsFixed(2),
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 2),
          Text(subtitle,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.16), fontSize: 7)),
        ],
      ),
    );
  }
}
