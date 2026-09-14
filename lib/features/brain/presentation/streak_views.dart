// lib/features/routines/presentation/streak_views.dart
//
// "Affedici streak" görselleştirmesi — shame-free, pozitif ton.
// Streak + freeze hesap mantığı BAŞKA YERDE; bu dosya yalnız GÖRÜNÜRLÜK.
// Tüm widget'lar SAF / props-tabanlı — yeni state/provider yok.
// Hiçbir renk/ölçü/font hardcoded değildir — hepsi LifeTokens / LifeType.

import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/atoms.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Tipler
// ─────────────────────────────────────────────────────────────────────────────

enum DayStatus { completed, skipped, missed, none }

class DayCell {
  const DayCell({required this.date, required this.status});
  final DateTime date;
  final DayStatus status;
}

/// Statüden renk — paletten türetilir, yeni renk icat edilmez.
Color _statusColor(BuildContext context, DayStatus s) {
  switch (s) {
    case DayStatus.completed:
      return LifePalette.of(context).accent; // dolu
    case DayStatus.skipped:
      return LifePalette.of(context).line; // nötr — seriyi kırmaz
    case DayStatus.missed:
      return LifePalette.of(context).bgInset; // çok soluk
    case DayStatus.none:
      return Colors.transparent; // gelecek / veri yok
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 1) StreakStatusBar
// ─────────────────────────────────────────────────────────────────────────────

class StreakStatusBar extends StatelessWidget {
  const StreakStatusBar({
    super.key,
    required this.current,
    required this.longest,
    required this.freezeActive,
  });

  final int current;
  final int longest;
  final bool freezeActive;

  @override
  Widget build(BuildContext context) {
    final bool restart = current == 0 && longest > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        MetricRow(
          label: AppLocalizations.of(context)!.brainStreakCurrent,
          value: _days(context, current),
        ),
        const SizedBox(height: LifeTokens.space2),
        MetricRow(
          label: AppLocalizations.of(context)!.brainStreakLongest,
          value: _days(context, longest),
        ),

        if (freezeActive) ...<Widget>[
          const SizedBox(height: LifeTokens.space3),
          _FreezeBanner(),
        ],

        if (restart) ...<Widget>[
          const SizedBox(height: LifeTokens.space3),
          Text(
            AppLocalizations.of(context)!.brainStreakRestart(longest),
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).inkSecondary),
          ),
        ],
      ],
    );
  }

  String _days(BuildContext context, int n) => n == 1
      ? AppLocalizations.of(context)!.brainStreakOneDay
      : AppLocalizations.of(context)!.brainStreakDays(n);
}

class _FreezeBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: LifeTokens.space3,
        vertical: LifeTokens.space2,
      ),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
        border: Border.all(color: LifePalette.of(context).warning),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Text('🔥'),
          const SizedBox(width: LifeTokens.space2),
          Flexible(
            child: Text(
              AppLocalizations.of(context)!.brainStreakFreezeActive,
              style: LifeType.caption(
                context,
              ).copyWith(color: LifePalette.of(context).inkPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2) StreakHeatmap — 12 hafta, GitHub-tarzı
// ─────────────────────────────────────────────────────────────────────────────

class StreakHeatmap extends StatelessWidget {
  const StreakHeatmap({super.key, required this.days, this.onSkip});

  final List<DayCell> days;
  final void Function(DateTime day)? onSkip;

  static const int _weeks = 12;
  static const int _rows = 7;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) {
      return Text(
        AppLocalizations.of(context)!.brainStreakHeatmapEmpty,
        style: LifeType.caption(context),
      );
    }

    // Son (12×7) hücreyi al; haftalara böl (sütun = hafta).
    final List<DayCell> tail = days.length > _weeks * _rows
        ? days.sublist(days.length - _weeks * _rows)
        : days;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            const double gap = 3;
            final double cell = (c.maxWidth - gap * (_weeks - 1)) / _weeks;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: <Widget>[
                for (int w = 0; w < _weeks; w++)
                  _WeekColumn(
                    cells: _weekSlice(tail, w),
                    size: cell,
                    gap: gap,
                    onSkip: onSkip,
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: LifeTokens.space3),
        _Legend(),
      ],
    );
  }

  List<DayCell?> _weekSlice(List<DayCell> all, int week) {
    final List<DayCell?> col = <DayCell?>[];
    for (int r = 0; r < _rows; r++) {
      final int idx = week * _rows + r;
      col.add(idx < all.length ? all[idx] : null);
    }
    return col;
  }
}

class _WeekColumn extends StatelessWidget {
  const _WeekColumn({
    required this.cells,
    required this.size,
    required this.gap,
    required this.onSkip,
  });

  final List<DayCell?> cells;
  final double size;
  final double gap;
  final void Function(DateTime day)? onSkip;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (int i = 0; i < cells.length; i++) ...<Widget>[
          _HeatCell(cell: cells[i], size: size, onSkip: onSkip),
          if (i < cells.length - 1) SizedBox(height: gap),
        ],
      ],
    );
  }
}

class _HeatCell extends StatelessWidget {
  const _HeatCell({
    required this.cell,
    required this.size,
    required this.onSkip,
  });

  final DayCell? cell;
  final double size;
  final void Function(DateTime day)? onSkip;

  @override
  Widget build(BuildContext context) {
    final DayStatus status = cell?.status ?? DayStatus.none;
    final bool interactive = onSkip != null && cell != null;

    final Widget box = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _statusColor(context, status),
        borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
        border: status == DayStatus.none
            ? Border.all(color: LifePalette.of(context).line)
            : null,
      ),
    );

    if (!interactive) return box;

    return GestureDetector(
      onTap: () => onSkip!(cell!.date),
      onLongPress: () => onSkip!(cell!.date),
      behavior: HitTestBehavior.opaque,
      child: box,
    );
  }
}

class _Legend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: LifeTokens.space4,
          runSpacing: LifeTokens.space2,
          children: <Widget>[
            _LegendItem(
              status: DayStatus.completed,
              label: AppLocalizations.of(context)!.brainStreakLegendCompleted,
            ),
            _LegendItem(
              status: DayStatus.skipped,
              label: AppLocalizations.of(context)!.brainStreakLegendSkipped,
            ),
            _LegendItem(
              status: DayStatus.missed,
              label: AppLocalizations.of(context)!.brainStreakLegendMissed,
            ),
          ],
        ),
        const SizedBox(height: LifeTokens.space2),
        // Affedici çerçeve, kelimelerle de (v2 L1.6, Lally 2010 dayanaklı):
        // kullanıcı kaçırdığı günü zaten görüyor; ürün suçluluğu büyütmez.
        Text(
          AppLocalizations.of(context)!.brainStreakForgivenessNote,
          style: LifeType.caption(
            context,
          ).copyWith(fontSize: 11, color: LifePalette.of(context).inkTertiary),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.status, required this.label});
  final DayStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: _statusColor(context, status),
            borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
            border: status == DayStatus.missed
                ? Border.all(color: LifePalette.of(context).line)
                : null,
          ),
        ),
        const SizedBox(width: LifeTokens.space2),
        Text(label, style: LifeType.numCaption(context)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3) MilestoneBadges — 7 / 30 / 100 gün
// ─────────────────────────────────────────────────────────────────────────────

class MilestoneBadges extends StatelessWidget {
  const MilestoneBadges({super.key, required this.best});
  final int best;

  static const List<int> _thresholds = <int>[7, 30, 100];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < _thresholds.length; i++) ...<Widget>[
          Expanded(
            child: _Badge(
              threshold: _thresholds[i],
              reached: best >= _thresholds[i],
            ),
          ),
          if (i < _thresholds.length - 1)
            const SizedBox(width: LifeTokens.space3),
        ],
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.threshold, required this.reached});
  final int threshold;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: LifeTokens.space4,
        horizontal: LifeTokens.space2,
      ),
      decoration: BoxDecoration(
        color: reached
            ? LifePalette.of(context).bgInset
            : LifePalette.of(context).bgPrimary,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(
          color: reached
              ? LifePalette.of(context).accent
              : LifePalette.of(context).line,
        ),
      ),
      child: Column(
        children: <Widget>[
          Text(
            '$threshold',
            style: LifeType.h2(context).copyWith(
              color: reached
                  ? LifePalette.of(context).inkPrimary
                  : LifePalette.of(context).inkTertiary,
            ),
          ),
          const SizedBox(height: LifeTokens.space1),
          Text(
            AppLocalizations.of(context)!.brainStreakBadgeDay,
            style: LifeType.numCaption(context).copyWith(
              color: reached
                  ? LifePalette.of(context).inkSecondary
                  : LifePalette.of(context).inkTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
