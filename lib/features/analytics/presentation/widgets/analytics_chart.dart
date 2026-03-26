import 'package:flutter/material.dart';

import 'package:lifeos/features/analytics/presentation/analytics_provider.dart';

class AnalyticsSparkline extends StatelessWidget {
  final List<double> values;
  final double maxY;
  final Color lineColor;
  final Color gridColor;

  const AnalyticsSparkline({
    super.key,
    required this.values,
    required this.maxY,
    required this.lineColor,
    required this.gridColor,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SparklinePainter(
        values: values,
        maxY: maxY,
        lineColor: lineColor,
        gridColor: gridColor,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class AnalyticsChartWithLabels extends StatelessWidget {
  final List<ChartPoint> series;
  final Color lineColor;
  final Color gridColor;
  final double maxY;

  const AnalyticsChartWithLabels({
    super.key,
    required this.series,
    required this.lineColor,
    required this.gridColor,
    required this.maxY,
  });

  @override
  Widget build(BuildContext context) {
    final values = series.map((e) => e.value).toList();
    final labels = series.map((e) => e.label).toList();
    final labelStep = _labelStep(labels.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 80,
          child: AnalyticsSparkline(
            values: values,
            maxY: maxY,
            lineColor: lineColor,
            gridColor: gridColor,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 16,
          child: Row(
            children: [
              for (int i = 0; i < labels.length; i++)
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _showLabel(i, labels.length, labelStep)
                        ? Text(
                            labels[i],
                            style: Theme.of(context).textTheme.labelSmall,
                            overflow: TextOverflow.ellipsis,
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static int _labelStep(int length) {
    if (length <= 4) return 1;
    if (length <= 8) return 2;
    if (length <= 12) return 3;
    return (length / 4).ceil();
  }

  static bool _showLabel(int index, int length, int step) {
    if (index == 0 || index == length - 1) return true;
    return index % step == 0;
  }
}

class AnalyticsStackedChartWithLabels extends StatefulWidget {
  final List<StackedPoint> series;
  final List<Color> colors;
  final Color gridColor;
  final double maxY;
  final List<String> categoryTitles;

  const AnalyticsStackedChartWithLabels({
    super.key,
    required this.series,
    required this.colors,
    required this.gridColor,
    required this.maxY,
    required this.categoryTitles,
  });

  @override
  State<AnalyticsStackedChartWithLabels> createState() =>
      _AnalyticsStackedChartWithLabelsState();
}

class _AnalyticsStackedChartWithLabelsState
    extends State<AnalyticsStackedChartWithLabels> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final labels = widget.series.map((e) => e.label).toList();
    final labelStep = _labelStep(labels.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 100,
          child: LayoutBuilder(
            builder: (context, constraints) {
              void updateIndex(Offset position) {
                if (widget.series.isEmpty) return;
                final barWidth = constraints.maxWidth / widget.series.length;
                final index = (position.dx / barWidth)
                    .floor()
                    .clamp(0, widget.series.length - 1);
                setState(() => _selectedIndex = index);
              }

              return MouseRegion(
                onHover: (event) => updateIndex(event.localPosition),
                onExit: (_) => setState(() => _selectedIndex = null),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) => updateIndex(details.localPosition),
                  onTapCancel: () => setState(() => _selectedIndex = null),
                  child: CustomPaint(
                    painter: _StackedAreaPainter(
                      series: widget.series,
                      colors: widget.colors,
                      gridColor: widget.gridColor,
                      maxY: widget.maxY,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 16,
          child: Row(
            children: [
              for (int i = 0; i < labels.length; i++)
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _showLabel(i, labels.length, labelStep)
                        ? Text(
                            labels[i],
                            style: Theme.of(context).textTheme.labelSmall,
                            overflow: TextOverflow.ellipsis,
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (_selectedIndex != null) _tooltipRow(context, _selectedIndex!),
      ],
    );
  }

  Widget _tooltipRow(BuildContext context, int index) {
    final point = widget.series[index];
    final label = point.label;
    final total = point.values.fold<double>(0.0, (sum, v) => sum + v);
    final items = <Widget>[];
    for (int i = 0; i < point.values.length; i++) {
      final value = point.values[i];
      if (value == 0) continue;
      final title = i < widget.categoryTitles.length
          ? widget.categoryTitles[i]
          : 'Cat ${i + 1}';
      items.add(Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: widget.colors[i % widget.colors.length].withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: widget.colors[i % widget.colors.length],
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text('$title: ${value.toStringAsFixed(1)}'),
          ],
        ),
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Selected: $label',
            style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('Total: ${total.toStringAsFixed(1)}'),
            ),
            ...items,
          ],
        ),
      ],
    );
  }

  static int _labelStep(int length) {
    if (length <= 4) return 1;
    if (length <= 8) return 2;
    if (length <= 12) return 3;
    return (length / 4).ceil();
  }

  static bool _showLabel(int index, int length, int step) {
    if (index == 0 || index == length - 1) return true;
    return index % step == 0;
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> values;
  final double maxY;
  final Color lineColor;
  final Color gridColor;

  _SparklinePainter({
    required this.values,
    required this.maxY,
    required this.lineColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final paintLine = Paint()
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..color = lineColor;

    final paintGrid = Paint()
      ..strokeWidth = 1
      ..color = gridColor;

    final safeMaxY = maxY <= 0 ? 1.0 : maxY;
    for (int i = 0; i <= safeMaxY.toInt(); i++) {
      final y = size.height * (1 - (i / safeMaxY));
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paintGrid);
    }

    final path = Path();
    for (int i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final v = values[i].clamp(0, safeMaxY);
      final y = size.height * (1 - (v / safeMaxY));

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paintLine);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.maxY != maxY ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor;
  }
}

class _StackedAreaPainter extends CustomPainter {
  final List<StackedPoint> series;
  final List<Color> colors;
  final Color gridColor;
  final double maxY;

  _StackedAreaPainter({
    required this.series,
    required this.colors,
    required this.gridColor,
    required this.maxY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty) return;

    final safeMaxY = maxY <= 0 ? 1.0 : maxY;
    final paintGrid = Paint()
      ..strokeWidth = 1
      ..color = gridColor;

    for (int i = 0; i <= safeMaxY.toInt(); i++) {
      final y = size.height * (1 - (i / safeMaxY));
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paintGrid);
    }

    final pointCount = series.length;
    final categoryCount = series.first.values.length;
    final denom = pointCount <= 1 ? 1 : (pointCount - 1);

    final cumulative = List.generate(
      pointCount,
      (i) {
        final sums = <double>[];
        double total = 0.0;
        for (final v in series[i].values) {
          total += v;
          sums.add(total);
        }
        return sums;
      },
    );

    for (int c = 0; c < categoryCount; c++) {
      final area = Path();
      final line = Path();
      for (int i = 0; i < pointCount; i++) {
        final x = (i / denom) * size.width;
        final topValue = cumulative[i][c];
        final topY = size.height * (1 - (topValue / safeMaxY));
        if (i == 0) {
          area.moveTo(x, topY);
          line.moveTo(x, topY);
        } else {
          area.lineTo(x, topY);
          line.lineTo(x, topY);
        }
      }

      for (int i = pointCount - 1; i >= 0; i--) {
        final x = (i / denom) * size.width;
        final bottomValue = c == 0 ? 0.0 : cumulative[i][c - 1];
        final bottomY = size.height * (1 - (bottomValue / safeMaxY));
        area.lineTo(x, bottomY);
      }
      area.close();

      final paint = Paint()
        ..color = colors[c % colors.length].withValues(alpha: 0.65)
        ..style = PaintingStyle.fill;
      final stroke = Paint()
        ..color = colors[c % colors.length].withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawPath(area, paint);
      canvas.drawPath(line, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _StackedAreaPainter oldDelegate) {
    return oldDelegate.series != series ||
        oldDelegate.colors != colors ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.maxY != maxY;
  }
}
