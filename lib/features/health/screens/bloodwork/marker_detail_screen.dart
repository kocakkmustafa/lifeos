import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/saved_value_change.dart';
import 'package:lifeos/domain/compute/bloodwork_trend.dart';
import 'package:lifeos/features/health/presentation/widgets/health_detail_parts.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog_copy.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart'
    show bloodworkEntriesProvider, bloodValue, bloodReferenceOf;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health_detail.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

/// Single blood marker (LIFE-UI-04, Gümüş Erik) — latest value, reference
/// range, trend and a plain explanation.
///
/// Trend and "consult a doctor" layer read the same source as
/// `/health/bloodwork` ([bloodworkEntriesProvider]), matched by exact
/// `BloodMarker.id` (never fuzzy). Both are KESİNLİKLE non-diagnostic: see
/// [lifeos.domain.compute.bloodwork_trend]. A value opens to
/// correct or delete it (L2-080); adding is done in the chat.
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
              value: bloodValue(latest.value, marker.unit),
              caption: bloodReferenceOf(s, marker),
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
            _ValuesCard(marker: marker, rows: rows!),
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

/// Every saved value of the marker, the newest day first; each opens.
class _ValuesCard extends StatelessWidget {
  final BloodMarker marker;
  final List<Map<String, dynamic>> rows;
  const _ValuesCard({required this.marker, required this.rows});

  @override
  Widget build(BuildContext context) {
    final values = <({String id, double value, DateTime day})>[];
    for (final r in rows) {
      final (id, value) = (r['id'], r['value']);
      final day = DateTime.tryParse('${r['date']}');
      if (r['markerId'] != marker.id || day == null) continue;
      if (id is! String || value is! num) continue;
      values.add((id: id, value: value.toDouble(), day: day));
    }
    values.sort((a, b) => b.day.compareTo(a.day));
    return LifeCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          for (final (i, v) in values.indexed)
            LifeRow(
              key: ValueKey('lab-value-${v.id}'),
              title: healthShortDate(context, v.day),
              value: bloodValue(v.value, marker.unit),
              divider: i < values.length - 1,
              onTap: () => openSavedRecord(
                context,
                bloodRecord(context, marker, v.id, v.value),
              ),
            ),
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
    double pos(double v) => marker.normalize(v);
    return LayoutBuilder(
      builder: (ctx, c) {
        final w = c.maxWidth;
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
            bloodValue(refLow, unit, digits: refLow < 10 ? 2 : 0),
            style: LifeType.numCaption(context),
          ),
          Text(
            bloodValue(refHigh, unit, digits: refHigh < 10 ? 2 : 0),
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
                '${l10n.bloodTrendTitle}: ${shown.map((pt) => bloodValue(pt.value, marker.unit)).join(', ')}',
          ),
          const SizedBox(height: 8),
          LifeRow(
            title: l10n.bloodTrendLatest,
            value: bloodValue(latest.value, marker.unit),
          ),
          LifeRow(
            title: l10n.bloodTrendPrevious,
            value: bloodValue(previous.value, marker.unit),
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

/// One saved value of [marker] as its page opens it.
SavedRecordActions bloodRecord(
  BuildContext context,
  BloodMarker marker,
  String id,
  double value,
) {
  final slot = SavedValueSlot.lab(id);
  final container = ProviderScope.containerOf(context, listen: false);
  void changed() => container.invalidate(bloodworkEntriesProvider);
  return SavedRecordActions(
    title: '${marker.shortName} · ${bloodValue(value, marker.unit)}',
    value: value,
    unit: marker.unit,
    correct: (n) => slot.correct({'value': n}, changed: changed),
    delete: () => slot.delete(changed: changed),
  );
}
