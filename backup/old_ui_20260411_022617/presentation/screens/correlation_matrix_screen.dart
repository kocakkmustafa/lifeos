import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../../correlation/presentation/providers/correlation_providers.dart';
import '../../../../shared/database/app_database.dart';

/// Heat map visualization of the correlation matrix.
class CorrelationMatrixScreen extends ConsumerWidget {
  const CorrelationMatrixScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(currentUserIdProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Korelasyon Matrisi', style: AppTextStyles.titleLarge),
        backgroundColor: AppColors.background,
      ),
      body: userId.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('Hata: $e', style: AppTextStyles.bodyMedium),
        ),
        data: (uid) => _MatrixBody(userId: uid),
      ),
    );
  }
}

/// Provider that fetches correlations for the matrix.
final _correlationsListProvider =
    FutureProvider.family<List<Correlation>, int>((ref, userId) async {
  return ref.watch(correlationDaoProvider).getCorrelations(userId);
});

class _MatrixBody extends ConsumerWidget {
  const _MatrixBody({required this.userId});
  final int userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final correlationsAsync = ref.watch(_correlationsListProvider(userId));

    return correlationsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text('Hata: $e', style: AppTextStyles.bodyMedium),
      ),
      data: (correlations) {
        if (correlations.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.grid_on,
                      size: 64, color: AppColors.textTertiary),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Henüz korelasyon verisi yok.\nVeri biriktikçe matris oluşacak.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),
          );
        }

        // Extract unique metric names.
        final metrics = <String>{};
        for (final c in correlations) {
          metrics.add(c.metricA);
          metrics.add(c.metricB);
        }
        final metricList = metrics.toList()..sort();

        // Build coefficient map.
        final coeffMap = <String, double>{};
        for (final c in correlations) {
          coeffMap['${c.metricA}|${c.metricB}'] = c.coefficient;
          coeffMap['${c.metricB}|${c.metricA}'] = c.coefficient;
        }
        // Diagonal = 1.0
        for (final m in metricList) {
          coeffMap['$m|$m'] = 1.0;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Metrikler arası korelasyon',
                  style: AppTextStyles.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Yeşil = pozitif, Kırmızı = negatif, Koyu = güçlü',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: CustomPaint(
                  size: Size(
                    (metricList.length + 1) * 60.0,
                    (metricList.length + 1) * 60.0,
                  ),
                  painter: _HeatMapPainter(
                    metrics: metricList,
                    coefficients: coeffMap,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Legend
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendItem(color: const Color(0xFFEF4444), label: '-1.0'),
                  const SizedBox(width: AppSpacing.sm),
                  _LegendItem(
                      color: AppColors.surfaceHigh, label: '0.0'),
                  const SizedBox(width: AppSpacing.sm),
                  _LegendItem(color: const Color(0xFF22C55E), label: '+1.0'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: AppTextStyles.labelSmall),
      ],
    );
  }
}

/// CustomPainter that renders the heat map grid.
class _HeatMapPainter extends CustomPainter {
  _HeatMapPainter({
    required this.metrics,
    required this.coefficients,
  });

  final List<String> metrics;
  final Map<String, double> coefficients;

  static const double _cellSize = 50.0;
  static const double _labelWidth = 60.0;

  @override
  void paint(Canvas canvas, Size size) {
    final n = metrics.length;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    // Draw row labels
    for (int i = 0; i < n; i++) {
      textPainter
        ..text = TextSpan(
          text: _shortLabel(metrics[i]),
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
          ),
        )
        ..layout(maxWidth: _labelWidth - 4);
      textPainter.paint(
        canvas,
        Offset(2, _labelWidth + i * _cellSize + (_cellSize - textPainter.height) / 2),
      );
    }

    // Draw column labels (rotated)
    for (int j = 0; j < n; j++) {
      canvas.save();
      canvas.translate(
        _labelWidth + j * _cellSize + _cellSize / 2,
        _labelWidth - 4,
      );
      canvas.rotate(-0.8);
      textPainter
        ..text = TextSpan(
          text: _shortLabel(metrics[j]),
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
          ),
        )
        ..layout(maxWidth: _labelWidth);
      textPainter.paint(canvas, Offset.zero);
      canvas.restore();
    }

    // Draw cells
    for (int i = 0; i < n; i++) {
      for (int j = 0; j < n; j++) {
        final key = '${metrics[i]}|${metrics[j]}';
        final coeff = coefficients[key] ?? 0.0;

        final rect = Rect.fromLTWH(
          _labelWidth + j * _cellSize,
          _labelWidth + i * _cellSize,
          _cellSize - 2,
          _cellSize - 2,
        );

        final paint = Paint()
          ..color = _colorForCoefficient(coeff)
          ..style = PaintingStyle.fill;

        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(4)),
          paint,
        );

        // Draw coefficient text
        textPainter
          ..text = TextSpan(
            text: coeff.toStringAsFixed(1),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w500,
            ),
          )
          ..layout();
        textPainter.paint(
          canvas,
          Offset(
            rect.center.dx - textPainter.width / 2,
            rect.center.dy - textPainter.height / 2,
          ),
        );
      }
    }
  }

  Color _colorForCoefficient(double coeff) {
    if (coeff > 0) {
      // Green scale
      return Color.lerp(
        const Color(0x33FFFFFF),
        const Color(0xFF22C55E),
        coeff.abs(),
      )!;
    } else if (coeff < 0) {
      // Red scale
      return Color.lerp(
        const Color(0x33FFFFFF),
        const Color(0xFFEF4444),
        coeff.abs(),
      )!;
    }
    return const Color(0x33FFFFFF);
  }

  String _shortLabel(String metric) {
    // Truncate long metric names.
    if (metric.length <= 8) return metric;
    return '${metric.substring(0, 7)}…';
  }

  @override
  bool shouldRepaint(covariant _HeatMapPainter oldDelegate) {
    return oldDelegate.metrics != metrics ||
        oldDelegate.coefficients != coefficients;
  }
}
