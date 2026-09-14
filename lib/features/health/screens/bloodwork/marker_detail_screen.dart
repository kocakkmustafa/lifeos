import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/domain/compute/bloodwork_trend.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/shared/widgets/glass_button.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog_copy.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart'
    show bloodworkEntriesProvider;

// Formerly `_bodySmall(context)` / `.label` / `.manrope(...)` — inlined
// here since the bridge is gone; values unchanged.
TextStyle _bodySmall(BuildContext context) => TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w400,
  color: LifePalette.of(context).inkTertiary,
  height: 1.4,
);

TextStyle _label(BuildContext context) => TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w600,
  color: LifePalette.of(context).inkTertiary,
  letterSpacing: 0.5,
  height: 1.3,
);

TextStyle _systemHeading(
  BuildContext context, {
  double? fontSize,
  FontWeight? fontWeight,
  Color? color,
  double? letterSpacing,
  double? height,
}) => TextStyle(
  fontSize: fontSize,
  fontWeight: fontWeight ?? FontWeight.w500,
  color: color ?? LifePalette.of(context).inkPrimary,
  letterSpacing: letterSpacing,
  height: height,
);

/// Single blood marker — reference range visualization + education + trend.
///
/// Trend and "consult a doctor" layer read the same source of truth as
/// `/health/bloodwork` ([bloodworkEntriesProvider]) — the raw
/// `{markerId, value, date}` maps written by [BloodworkEntryScreen], matched
/// against this marker by exact `BloodMarker.id` equality (never fuzzy name
/// matching). Both sections are KESİNLİKLE non-diagnostic: see
/// [lifeos.domain.compute.bloodwork_trend] for the rules.
class MarkerDetailScreen extends ConsumerWidget {
  final String markerId;
  const MarkerDetailScreen({super.key, required this.markerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marker = findMarker(markerId);
    if (marker == null) {
      return Scaffold(
        backgroundColor: LifePalette.of(context).bgPrimary,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: Center(
          child: Text(
            AppLocalizations.of(context)!.healthMarkerNotFound,
            style: TextStyle(color: LifePalette.of(context).inkPrimary),
          ),
        ),
      );
    }

    final entriesAsync = ref.watch(bloodworkEntriesProvider);

    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_rounded,
            color: LifePalette.of(context).inkPrimary,
            size: 20,
          ),
          onPressed: () => context.pop(),
        ),
        title: Text(
          marker.shortName,
          style: _systemHeading(
            context,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            _HeroCard(marker: marker),
            const SizedBox(height: 16),
            _RangeCard(marker: marker),
            const SizedBox(height: 16),
            ...entriesAsync.when(
              data: (rows) {
                final series = markerSeries(rows, markerId: marker.id);
                if (series.isEmpty) return const <Widget>[];
                final flag = consultFlag(
                  series: series,
                  refLow: marker.refLow,
                  refHigh: marker.refHigh,
                );
                return <Widget>[
                  _TrendCard(marker: marker, series: series),
                  const SizedBox(height: 16),
                  if (flag != ConsultFlag.none) ...[
                    _ConsultCard(flag: flag),
                    const SizedBox(height: 16),
                  ],
                ];
              },
              // Transient states — honest silence rather than a placeholder
              // that could be mistaken for "no data" or fabricated content.
              loading: () => const <Widget>[],
              error: (_, _) => const <Widget>[],
            ),
            const _ReferenceGuidanceCard(),
            const SizedBox(height: 24),
            GlassButton(
              label: AppLocalizations.of(context)!.healthEnterNewValue,
              icon: Icons.add_rounded,
              variant: GlassButtonVariant.primary,
              expand: true,
              onPressed: () {
                HapticFeedback.lightImpact();
                context.push('/health/bloodwork/entry?marker=${marker.id}');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final BloodMarker marker;
  const _HeroCard({required this.marker});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(LifeTokens.radiusSheet),
                  color: LifePalette.of(context).accent.withValues(alpha: 0.12),
                  border: Border.all(
                    color: LifePalette.of(
                      context,
                    ).accent.withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  marker.category.icon,
                  color: LifePalette.of(context).accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      marker.nameOf(AppLocalizations.of(context)!),
                      style: _systemHeading(
                        context,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      marker.category.labelOf(AppLocalizations.of(context)!),
                      style: _label(
                        context,
                      ).copyWith(color: LifePalette.of(context).accent),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            marker.descriptionOf(AppLocalizations.of(context)!),
            style: _bodySmall(context),
          ),
        ],
      ),
    );
  }
}

class _RangeCard extends StatelessWidget {
  final BloodMarker marker;
  const _RangeCard({required this.marker});

  @override
  Widget build(BuildContext context) {
    final oLow = marker.optimalLow ?? marker.refLow;
    final oHigh = marker.optimalHigh ?? marker.refHigh;
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.healthReferenceRange,
            style: _systemHeading(
              context,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          _RangeBar(marker: marker),
          const SizedBox(height: 16),
          _RangeLabels(
            refLow: marker.refLow,
            refHigh: marker.refHigh,
            unit: marker.unit,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatusChip(
                status: BloodMarkerStatus.low,
                label: AppLocalizations.of(context)!.healthStatusLow,
              ),
              _StatusChip(
                status: BloodMarkerStatus.optimal,
                label: AppLocalizations.of(context)!.healthStatusOptimal,
              ),
              _StatusChip(
                status: BloodMarkerStatus.borderline,
                label: AppLocalizations.of(context)!.healthStatusBorderlineLong,
              ),
              _StatusChip(
                status: BloodMarkerStatus.high,
                label: AppLocalizations.of(context)!.healthStatusHigh,
              ),
            ],
          ),
          if (marker.optimalLow != null || marker.optimalHigh != null) ...[
            const SizedBox(height: 14),
            Text(
              'Optimal: ${oLow.toStringAsFixed(oLow < 10 ? 1 : 0)} – '
              '${oHigh.toStringAsFixed(oHigh < 10 ? 1 : 0)} ${marker.unit}',
              style: _bodySmall(
                context,
              ).copyWith(color: LifePalette.of(context).accent),
            ),
          ],
        ],
      ),
    );
  }
}

class _RangeBar extends StatelessWidget {
  final BloodMarker marker;
  const _RangeBar({required this.marker});

  @override
  Widget build(BuildContext context) {
    final oLow = marker.optimalLow ?? marker.refLow;
    final oHigh = marker.optimalHigh ?? marker.refHigh;
    final span = marker.refHigh - marker.refLow;
    final optLowPct = span > 0
        ? ((oLow - marker.refLow) / span).clamp(0.0, 1.0)
        : 0.0;
    final optHighPct = span > 0
        ? ((oHigh - marker.refLow) / span).clamp(0.0, 1.0)
        : 1.0;

    return LayoutBuilder(
      builder: (ctx, c) {
        final w = c.maxWidth;
        return SizedBox(
          height: 14,
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF3B82F6), // low — blue
                      Color(0xFFC86B3C), // optimal — lime
                      Color(0xFFC86B3C),
                      Color(0xFFEF4444), // high — red
                    ],
                    stops: [0.0, 0.25, 0.75, 1.0],
                  ),
                ),
              ),
              // Optimal band markers
              Positioned(
                left: (w * optLowPct).clamp(0, w - 2),
                top: -4,
                child: Container(
                  width: 2,
                  height: 22,
                  color: LifePalette.of(context).onAccent,
                ),
              ),
              Positioned(
                left: (w * optHighPct).clamp(0, w - 2),
                top: -4,
                child: Container(
                  width: 2,
                  height: 22,
                  color: LifePalette.of(context).onAccent,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RangeLabels extends StatelessWidget {
  final double refLow;
  final double refHigh;
  final String unit;
  const _RangeLabels({
    required this.refLow,
    required this.refHigh,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        runSpacing: 8,
        children: [
          Text(
            '${refLow.toStringAsFixed(refLow < 10 ? 2 : 0)} $unit',
            style: _bodySmall(
              context,
            ).copyWith(color: LifePalette.of(context).inkSecondary),
          ),
          Text(
            '${refHigh.toStringAsFixed(refHigh < 10 ? 2 : 0)} $unit',
            style: _bodySmall(
              context,
            ).copyWith(color: LifePalette.of(context).inkSecondary),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final BloodMarkerStatus status;
  final String label;
  const _StatusChip({required this.status, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: status.colorOf(LifePalette.of(context)).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: status
              .colorOf(LifePalette.of(context))
              .withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: status.colorOf(LifePalette.of(context)),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: status.colorOf(LifePalette.of(context)),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Trend card — a real per-marker history read from [bloodworkEntriesProvider]
/// (never fabricated). Two-plus points draw a chart; a single point shows an
/// honest "not enough data yet" line instead of a fake curve.
class _TrendCard extends StatelessWidget {
  final BloodMarker marker;
  final List<MarkerPoint> series;
  const _TrendCard({required this.marker, required this.series});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.bloodTrendTitle,
            style: _systemHeading(
              context,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          if (series.length < 2)
            Text(l10n.bloodTrendSingle, style: _bodySmall(context))
          else ...[
            _TrendChart(marker: marker, series: series),
            const SizedBox(height: 14),
            _TrendSummary(marker: marker, series: series),
          ],
        ],
      ),
    );
  }
}

/// fl_chart line chart: reference band shaded, points plotted by real value —
/// including points that fall outside the band, so an out-of-range reading is
/// never clipped out of view.
class _TrendChart extends StatelessWidget {
  final BloodMarker marker;
  final List<MarkerPoint> series;
  const _TrendChart({required this.marker, required this.series});

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[
      for (int i = 0; i < series.length; i++)
        FlSpot(i.toDouble(), series[i].value),
    ];
    final values = series.map((p) => p.value).toList();
    final dataMin = values.reduce((a, b) => a < b ? a : b);
    final dataMax = values.reduce((a, b) => a > b ? a : b);
    final lowBound = marker.refLow < dataMin ? marker.refLow : dataMin;
    final highBound = marker.refHigh > dataMax ? marker.refHigh : dataMax;
    final pad = (highBound - lowBound) * 0.15;
    final minY = lowBound - (pad > 0 ? pad : 1);
    final maxY = highBound + (pad > 0 ? pad : 1);

    String dateLabel(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}';

    return SizedBox(
      height: 160,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (series.length - 1).toDouble(),
          minY: minY,
          maxY: maxY,
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                getTitlesWidget: (value, meta) {
                  final i = value.round();
                  if (i != 0 && i != series.length - 1) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      dateLabel(series[i].date),
                      style: _bodySmall(context),
                    ),
                  );
                },
              ),
            ),
          ),
          rangeAnnotations: RangeAnnotations(
            horizontalRangeAnnotations: [
              HorizontalRangeAnnotation(
                y1: marker.refLow,
                y2: marker.refHigh,
                color: LifePalette.of(context).accent.withValues(alpha: 0.08),
              ),
            ],
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touched) => touched.map((s) {
                final p = series[s.spotIndex];
                final v = p.value.toStringAsFixed(p.value < 10 ? 1 : 0);
                return LineTooltipItem(
                  '$v ${marker.unit}\n${dateLabel(p.date)}',
                  TextStyle(
                    color: LifePalette.of(context).onAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }).toList(),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: LifePalette.of(context).accent,
              barWidth: 2.5,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, bar, index) =>
                    FlDotCirclePainter(
                      radius: 3,
                      color: LifePalette.of(context).accent,
                      strokeWidth: 0,
                    ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: LifePalette.of(context).accent.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Latest/previous value + a neutral (non-judgmental) direction label —
/// "rising" is not framed as good or bad, since that depends on the marker.
class _TrendSummary extends StatelessWidget {
  final BloodMarker marker;
  final List<MarkerPoint> series;
  const _TrendSummary({required this.marker, required this.series});

  static String _fmt(double v) => v.toStringAsFixed(v < 10 ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final latest = series.last;
    final previous = series[series.length - 2];
    final direction = trendDirection(
      series: series,
      refLow: marker.refLow,
      refHigh: marker.refHigh,
    );
    final dirLabel = switch (direction) {
      TrendDirection.rising => l10n.bloodTrendRising,
      TrendDirection.falling => l10n.bloodTrendFalling,
      TrendDirection.stable => l10n.bloodTrendStable,
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.bloodTrendLatest, style: _label(context)),
              const SizedBox(height: 2),
              Text(
                '${_fmt(latest.value)} ${marker.unit}',
                style: _systemHeading(
                  context,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.bloodTrendPrevious, style: _label(context)),
              const SizedBox(height: 2),
              Text(
                '${_fmt(previous.value)} ${marker.unit}',
                style: _bodySmall(
                  context,
                ).copyWith(color: LifePalette.of(context).inkSecondary),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: LifePalette.of(context).bgInset,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: LifePalette.of(context).line),
          ),
          child: Text(
            dirLabel,
            style: _label(
              context,
            ).copyWith(color: LifePalette.of(context).inkSecondary),
          ),
        ),
      ],
    );
  }
}

/// "Talk to a doctor" layer — only rendered when [consultFlag] returns a
/// non-`none` flag (see `lifeos/domain/compute/bloodwork_trend.dart`).
/// KESİNLİKLE non-diagnostic: never names a disease, always paired with the
/// [AppLocalizations.bloodConsultDisclaimer] disclaimer.
class _ConsultCard extends StatelessWidget {
  final ConsultFlag flag;
  const _ConsultCard({required this.flag});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final message = flag == ConsultFlag.severeOutOfRange
        ? l10n.bloodConsultSevere
        : l10n.bloodConsultPersistent;
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.health_and_safety_rounded,
                color: LifePalette.of(context).warning,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: _bodySmall(
                    context,
                  ).copyWith(color: LifePalette.of(context).inkPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.bloodConsultDisclaimer,
            style: _bodySmall(context).copyWith(
              color: LifePalette.of(context).inkTertiary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferenceGuidanceCard extends StatelessWidget {
  const _ReferenceGuidanceCard();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ImpactRow(
            color: LifePalette.of(context).accent,
            icon: Icons.info_outline_rounded,
            title: AppLocalizations.of(context)!.bloodCatalogRangeTitle,
            body: AppLocalizations.of(context)!.bloodCatalogRangeBody,
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: LifePalette.of(context).line),
          const SizedBox(height: 14),
          _ImpactRow(
            color: LifePalette.of(context).accent,
            icon: Icons.medical_information_outlined,
            title: AppLocalizations.of(context)!.bloodCatalogReviewTitle,
            body: AppLocalizations.of(context)!.bloodCatalogReviewBody,
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.bloodCatalogUrgentNotice,
            style: _bodySmall(context).copyWith(
              color: LifePalette.of(context).inkTertiary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImpactRow extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final String body;
  const _ImpactRow({
    required this.color,
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.15),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: _systemHeading(
                  context,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(body, style: _bodySmall(context)),
            ],
          ),
        ),
      ],
    );
  }
}
