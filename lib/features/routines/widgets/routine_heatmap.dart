import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_rutin.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Rutin tamamlama ısı haritası: 7 satır (Pzt–Paz) × [weeks] sütun (hafta).
///
/// Renk tek başına anlam taşımaz (Gümüş Erik): tamam = dolu kare, atlandı =
/// içi boş çerçeveli kare, kayıt yok = soluk kare; altında metin göstergesi ve
/// bir özet cümlesi vardır. Ekran okuyucu tek bir özet okur; 84 hücrenin her
/// biri ayrı okunmaz.
class RoutineHeatmap extends StatelessWidget {
  /// Tamamlanan günler, `YYYY-MM-DD`.
  final Set<String> completedDates;

  /// Bilinçli atlanan günler (v2 L2.2): ne dolu ne soluk.
  final Set<String> skippedDates;

  /// Test / golden için "bugün" geçersiz kılma.
  final DateTime? now;

  /// Kaç hafta geriye çizilir.
  final int weeks;

  const RoutineHeatmap({
    super.key,
    required this.completedDates,
    this.skippedDates = const {},
    this.now,
    this.weeks = 12,
  });

  static String _key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final today = now ?? DateTime.now();
    // Sağdaki sütun içinde bulunulan hafta olsun: bu haftanın Pazarı.
    final endSunday = today.add(Duration(days: 7 - today.weekday));

    // Penceredeki sayılar (özet cümlesi için), gelecek günler hariç.
    var doneCount = 0;
    var skippedCount = 0;
    for (var w = 0; w < weeks; w++) {
      final weekEnd = endSunday.subtract(Duration(days: 7 * (weeks - 1 - w)));
      for (var d = 0; d < 7; d++) {
        final date = weekEnd.subtract(Duration(days: 6 - d));
        if (date.isAfter(today)) continue;
        final key = _key(date);
        if (completedDates.contains(key)) {
          doneCount++;
        } else if (skippedDates.contains(key)) {
          skippedCount++;
        }
      }
    }
    final summary = s.heatmapSummary(doneCount, skippedCount);

    return Semantics(
      container: true,
      image: true,
      label: summary,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (ctx, constraints) {
                final cell = ((constraints.maxWidth - 24) / weeks).clamp(
                  8.0,
                  18.0,
                );
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MonthLabelRow(
                      weeks: weeks,
                      endSunday: endSunday,
                      cellSize: cell,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: List.generate(weeks, (weekIdx) {
                        final weekEnd = endSunday.subtract(
                          Duration(days: 7 * (weeks - 1 - weekIdx)),
                        );
                        return Padding(
                          padding: EdgeInsets.only(
                            right: weekIdx == weeks - 1 ? 0 : 2,
                          ),
                          child: Column(
                            children: List.generate(7, (dayIdx) {
                              final date = weekEnd.subtract(
                                Duration(days: 6 - dayIdx),
                              );
                              final key = _key(date);
                              final done = completedDates.contains(key);
                              final skipped =
                                  !done && skippedDates.contains(key);
                              final isFuture = date.isAfter(today);
                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: dayIdx == 6 ? 0 : 2,
                                ),
                                child: _Cell(
                                  key: ValueKey('routine-heatmap-cell-$key'),
                                  size: cell,
                                  state: isFuture
                                      ? _CellState.future
                                      : done
                                      ? _CellState.done
                                      : skipped
                                      ? _CellState.skipped
                                      : _CellState.none,
                                  palette: p,
                                ),
                              );
                            }),
                          ),
                        );
                      }),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _LegendItem(
                  state: _CellState.done,
                  label: s.heatmapLegendDone,
                  palette: p,
                ),
                _LegendItem(
                  state: _CellState.skipped,
                  label: s.heatmapLegendSkipped,
                  palette: p,
                ),
                _LegendItem(
                  state: _CellState.none,
                  label: s.heatmapLegendNone,
                  palette: p,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(summary, style: LifeType.caption(context)),
          ],
        ),
      ),
    );
  }
}

enum _CellState { done, skipped, none, future }

class _Cell extends StatelessWidget {
  final double size;
  final _CellState state;
  final LifePalette palette;
  const _Cell({
    super.key,
    required this.size,
    required this.state,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: switch (state) {
          _CellState.done => p.accent,
          _CellState.skipped => Colors.transparent,
          _CellState.none => p.accentSoft,
          _CellState.future => Colors.transparent,
        },
        borderRadius: BorderRadius.circular(3),
        border: switch (state) {
          _CellState.skipped => Border.all(color: p.accent, width: 1.5),
          _CellState.future => Border.all(color: p.line, width: 0.5),
          _ => null,
        },
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final _CellState state;
  final String label;
  final LifePalette palette;
  const _LegendItem({
    required this.state,
    required this.label,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Cell(size: 14, state: state, palette: palette),
        const SizedBox(width: 6),
        Flexible(child: Text(label, style: LifeType.caption(context))),
      ],
    );
  }
}

class _MonthLabelRow extends StatelessWidget {
  final int weeks;
  final DateTime endSunday;
  final double cellSize;

  const _MonthLabelRow({
    required this.weeks,
    required this.endSunday,
    required this.cellSize,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final months = <int, String>{
      1: l10n.routinesMonthJan,
      2: l10n.routinesMonthFeb,
      3: l10n.routinesMonthMar,
      4: l10n.routinesMonthApr,
      5: l10n.routinesMonthMay,
      6: l10n.routinesMonthJun,
      7: l10n.routinesMonthJul,
      8: l10n.routinesMonthAug,
      9: l10n.routinesMonthSep,
      10: l10n.routinesMonthOct,
      11: l10n.routinesMonthNov,
      12: l10n.routinesMonthDec,
    };
    final style = LifeType.caption(context).copyWith(color: p.inkSecondary);
    final scaler = MediaQuery.textScalerOf(context);
    final pitch = cellSize + 2;
    final total = pitch * weeks - 2;
    final probe = TextPainter(
      text: TextSpan(text: 'Mg', style: style),
      textScaler: scaler,
      textDirection: Directionality.of(context),
      maxLines: 1,
    )..layout();
    final height = probe.height.ceilToDouble();
    probe.dispose();

    // Etiketler hücre genişliğinden geniş olabilir: serbest konumlanır, sağ
    // kenara sığmayan ya da öncekiyle çakışan ay adı atlanır.
    int? lastShown;
    var lastRight = -1.0;
    final labels = <Widget>[];
    for (var i = 0; i < weeks; i++) {
      final weekEnd = endSunday.subtract(Duration(days: 7 * (weeks - 1 - i)));
      final month = weekEnd.month;
      if (month == lastShown) continue;
      lastShown = month;
      final text = months[month];
      if (text == null) continue;
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textScaler: scaler,
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      final left = i * pitch;
      if (left + w > total || left < lastRight + 4) continue;
      lastRight = left + w;
      labels.add(
        Positioned(
          left: left,
          child: Text(text, style: style, maxLines: 1, softWrap: false),
        ),
      );
    }
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(children: labels),
    );
  }
}
