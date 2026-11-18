import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/domain/compute/bloodwork_trend.dart';
import 'package:lifeos/features/health/presentation/widgets/health_detail_parts.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog_copy.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart'
    show bloodworkEntriesProvider, bloodFmt, bloodStatusTone;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health_detail.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Single blood marker (LIFE-UI-04, Gümüş Erik) — latest value, reference
/// range, trend and a plain explanation.
///
/// Trend and "consult a doctor" layer read the same source as
/// `/health/bloodwork` ([bloodworkEntriesProvider]), matched by exact
/// `BloodMarker.id` (never fuzzy). Both are KESİNLİKLE non-diagnostic: see
/// [lifeos.domain.compute.bloodwork_trend]. Read-only: adding, correcting or
/// deleting a value is not available on screen.
class MarkerDetailScreen extends ConsumerWidget {
  final String markerId;
  const MarkerDetailScreen({super.key, required this.markerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final marker = findMarker(markerId);
    if (marker == null) {
      return LifeScreenScaffold(
        title: l10n.healthMarkerNotFound,
        showBack: true,
        child: const SizedBox.shrink(),
      );
    }

    final rows = ref.watch(bloodworkEntriesProvider).asData?.value;
    final series = rows == null
        ? const <MarkerPoint>[]
        : markerSeries(rows, markerId: marker.id);
    final flag = series.isEmpty
        ? ConsultFlag.none
        : consultFlag(
            series: series,
            refLow: marker.refLow,
            refHigh: marker.refHigh,
          );
    final latest = series.isEmpty ? null : series.last;
    final p = LifePalette.of(context);

    return LifeScreenScaffold(
      title: marker.nameOf(l10n),
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          if (latest != null)
            LifeHeroCard(
              label:
                  '${marker.shortName} · ${healthShortDate(context, latest.date)}',
              value: '${bloodFmt(latest.value)} ${marker.unit}',
              caption:
                  '${marker.statusFor(latest.value).labelOf(l10n)} · '
                  '${s.bloodReference(bloodFmt(marker.refLow), bloodFmt(marker.refHigh), marker.unit)}',
            )
          else
            LifeCard(
              title: marker.category.labelOf(l10n),
              child: Text(
                marker.unit,
                style: LifeType.caption(
                  context,
                ).copyWith(color: p.inkSecondary),
              ),
            ),
          const SizedBox(height: 16),
          _RangeCard(marker: marker, latest: latest?.value),
          const SizedBox(height: 16),
          if (series.isNotEmpty) ...[
            _TrendCard(marker: marker, series: series),
            const SizedBox(height: 16),
            if (flag != ConsultFlag.none) ...[
              _ConsultCard(flag: flag),
              const SizedBox(height: 16),
            ],
          ],
          LifeInsightCard(tag: s.thisValue, text: marker.descriptionOf(l10n)),
          const SizedBox(height: 16),
          const _ReferenceGuidanceCard(),
          const SizedBox(height: 20),
          LifeChatLink(label: s.chatAsk),
          const HealthNotMedical(),
        ],
      ),
    );
  }
}

class _RangeCard extends StatelessWidget {
  final BloodMarker marker;
  final double? latest;
  const _RangeCard({required this.marker, required this.latest});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final oLow = marker.optimalLow ?? marker.refLow;
    final oHigh = marker.optimalHigh ?? marker.refHigh;
    return LifeCard(
      title: l10n.healthReferenceRange,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          _RangeBar(marker: marker, latest: latest),
          const SizedBox(height: 12),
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
              for (final st in BloodMarkerStatus.values)
                HealthPill(
                  label: st.labelOf(l10n),
                  tone: bloodStatusTone(p, st),
                ),
            ],
          ),
          if (marker.optimalLow != null || marker.optimalHigh != null) ...[
            const SizedBox(height: 14),
            Text(
              '${l10n.healthStatusOptimal}: ${bloodFmt(oLow)} – '
              '${bloodFmt(oHigh)} ${marker.unit}',
              style: LifeType.caption(context).copyWith(color: p.accentText),
            ),
          ],
        ],
      ),
    );
  }
}

class _RangeBar extends StatelessWidget {
  final BloodMarker marker;
  final double? latest;
  const _RangeBar({required this.marker, required this.latest});

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final oLow = marker.optimalLow ?? marker.refLow;
    final oHigh = marker.optimalHigh ?? marker.refHigh;
    final span = marker.refHigh - marker.refLow;
    double pos(double v) =>
        span > 0 ? ((v - marker.refLow) / span).clamp(0.0, 1.0) : 0.5;
    return LayoutBuilder(
      builder: (ctx, c) {
        final w = c.maxWidth;
        final a = w * pos(oLow);
        final b = w * pos(oHigh);
        return SizedBox(
          height: 16,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 4,
                height: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.barTrack,
                    borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
                  ),
                ),
              ),
              Positioned(
                left: a,
                width: (b - a).clamp(2.0, w),
                top: 4,
                height: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.accent.withValues(alpha: .45),
                    borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
                  ),
                ),
              ),
              if (latest != null)
                Positioned(
                  left: (w * pos(latest!) - 8).clamp(0.0, w - 16),
                  top: 0,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: p.copper,
                      shape: BoxShape.circle,
                      border: Border.all(color: p.bgPrimary, width: 2),
                    ),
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
            style: LifeType.numCaption(context),
          ),
          Text(
            '${refHigh.toStringAsFixed(refHigh < 10 ? 2 : 0)} $unit',
            style: LifeType.numCaption(context),
          ),
        ],
      ),
    );
  }
}

/// Trend card — a real per-marker history (never fabricated). Two-plus points
/// draw a column chart; a single point shows an honest "not enough data yet".
class _TrendCard extends StatelessWidget {
  final BloodMarker marker;
  final List<MarkerPoint> series;
  const _TrendCard({required this.marker, required this.series});

  static String _label(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (series.length < 2) {
      return LifeCard(
        title: l10n.bloodTrendTitle,
        child: Text(l10n.bloodTrendSingle, style: LifeType.caption(context)),
      );
    }
    final shown = series.length > 8
        ? series.sublist(series.length - 8)
        : series;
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
    return LifeCard(
      title: l10n.bloodTrendTitle,
      child: Column(
        children: [
          LifeColumnChart(
            values: [for (final pt in shown) pt.value],
            labels: [for (final pt in shown) _label(pt.date)],
            target: marker.refHigh,
            semanticLabel:
                '${l10n.bloodTrendTitle}: ${shown.map((pt) => '${bloodFmt(pt.value)} ${marker.unit}').join(', ')}',
          ),
          const SizedBox(height: 8),
          LifeRow(
            title: l10n.bloodTrendLatest,
            value: '${bloodFmt(latest.value)} ${marker.unit}',
          ),
          LifeRow(
            title: l10n.bloodTrendPrevious,
            value: '${bloodFmt(previous.value)} ${marker.unit}',
          ),
          LifeRow(title: dirLabel, divider: false),
        ],
      ),
    );
  }
}

/// "Talk to a doctor" layer — only when [consultFlag] is not `none`.
/// KESİNLİKLE non-diagnostic: never names a disease, always paired with the
/// [AppLocalizations.bloodConsultDisclaimer] disclaimer.
class _ConsultCard extends StatelessWidget {
  final ConsultFlag flag;
  const _ConsultCard({required this.flag});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final message = flag == ConsultFlag.severeOutOfRange
        ? l10n.bloodConsultSevere
        : l10n.bloodConsultPersistent;
    return LifeInsightCard(
      tag: s.consultTag,
      text: message,
      footer: Text(
        l10n.bloodConsultDisclaimer,
        style: LifeType.caption(context),
      ),
    );
  }
}

class _ReferenceGuidanceCard extends StatelessWidget {
  const _ReferenceGuidanceCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifeCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.bloodCatalogRangeTitle, style: LifeType.cardTitle(context)),
          const SizedBox(height: 4),
          Text(l10n.bloodCatalogRangeBody, style: LifeType.caption(context)),
          const SizedBox(height: 12),
          Text(
            l10n.bloodCatalogReviewTitle,
            style: LifeType.cardTitle(context),
          ),
          const SizedBox(height: 4),
          Text(l10n.bloodCatalogReviewBody, style: LifeType.caption(context)),
          const SizedBox(height: 12),
          Text(l10n.bloodCatalogUrgentNotice, style: LifeType.caption(context)),
        ],
      ),
    );
  }
}
