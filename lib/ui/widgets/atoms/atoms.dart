import 'package:flutter/material.dart';

import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';

// ─── Section header ──────────────────────────────────────────────────────────
/// 11px UPPERCASE label (Inter, letter-spaced) used to introduce a section.
class SectionHeader extends StatelessWidget {
  final String text;
  final EdgeInsetsGeometry? padding;
  const SectionHeader(this.text, {super.key, this.padding});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: padding ?? const EdgeInsets.only(top: AppSpace.s4, bottom: AppSpace.s2),
      child: Text(
        text.toUpperCase(),
        style: AppTypography.label(color: t.inkTertiary),
      ),
    );
  }
}

// ─── Domain dot ──────────────────────────────────────────────────────────────
/// 6px filled circle, color-mapped to a domain key.
class DomainDot extends StatelessWidget {
  final String domain;
  final double size;
  const DomainDot(this.domain, {super.key, this.size = 6});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.lifeos.domainColor(domain),
        shape: BoxShape.circle,
      ),
    );
  }
}

// ─── Sync badge ──────────────────────────────────────────────────────────────
enum SyncState { synced, syncing, offline }

/// Top-right header dot indicating cloud-sync state.
class SyncBadge extends StatelessWidget {
  final SyncState state;
  const SyncBadge({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final (color, label) = switch (state) {
      SyncState.synced => (t.success, 'senkronize'),
      SyncState.syncing => (t.warning, 'senkronize ediliyor'),
      SyncState.offline => (t.inkTertiary, 'çevrimdışı'),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpace.s2),
        Text(label,
            style: AppTypography.label(color: t.inkSecondary)
                .copyWith(letterSpacing: 0.4)),
      ],
    );
  }
}

// ─── Pill nav ────────────────────────────────────────────────────────────────
/// Horizontal scrolling tab strip. Active tab fills with ink-primary, others
/// transparent. No badges, no underlines.
class PillNav extends StatelessWidget {
  final List<String> tabs;
  final int activeIndex;
  final ValueChanged<int> onTap;
  const PillNav({
    super.key,
    required this.tabs,
    required this.activeIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpace.s2),
        itemBuilder: (_, i) {
          final active = i == activeIndex;
          return InkWell(
            borderRadius: BorderRadius.circular(AppRadius.full),
            onTap: () => onTap(i),
            child: AnimatedContainer(
              duration: AppMotion.short,
              curve: AppMotion.easeOut,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.s4, vertical: AppSpace.s2),
              decoration: BoxDecoration(
                color: active ? t.inkPrimary : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: active
                    ? null
                    : Border.all(color: t.line, width: 1),
              ),
              alignment: Alignment.center,
              child: Text(
                tabs[i],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: active ? t.bgPrimary : t.inkSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Metric row ──────────────────────────────────────────────────────────────
/// Label on the left (sans), value on the right (mono · tabular-nums).
class MetricRow extends StatelessWidget {
  final String label;
  final String value;
  final String? sub; // optional second line under the value
  final VoidCallback? onTap;
  const MetricRow({
    super.key,
    required this.label,
    required this.value,
    this.sub,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: TextStyle(fontSize: 14, color: t.inkPrimary)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(value, style: AppTypography.mono(size: 14, color: t.inkPrimary)),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(sub!,
                        style: AppTypography.mono(
                            size: 11,
                            weight: FontWeight.w400,
                            color: t.inkTertiary)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Progress line ───────────────────────────────────────────────────────────
/// 4-px horizontal track, single accent fill, percentage right-aligned mono.
class ProgressLine extends StatelessWidget {
  final double value; // 0..1
  final double? max; // optional, for label
  final double? current;
  final String? label;
  final Color? color;
  const ProgressLine({
    super.key,
    required this.value,
    this.max,
    this.current,
    this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final c = color ?? t.accent;
    final clamped = value.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null || (current != null && max != null))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.s1),
            child: Row(
              children: [
                if (label != null)
                  Expanded(
                    child: Text(label!,
                        style: TextStyle(fontSize: 13, color: t.inkPrimary)),
                  )
                else
                  const Spacer(),
                if (current != null && max != null)
                  Text('${current!.toStringAsFixed(0)} / ${max!.toStringAsFixed(0)}',
                      style: AppTypography.mono(size: 12, color: t.inkSecondary))
                else
                  Text('${(clamped * 100).round()}%',
                      style: AppTypography.mono(size: 12, color: t.inkSecondary)),
              ],
            ),
          ),
        Container(
          height: 4,
          decoration: BoxDecoration(
            color: t.bgInset,
            borderRadius: BorderRadius.circular(2),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: clamped,
            child: Container(
              decoration: BoxDecoration(
                color: c,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Ritual checkbox ─────────────────────────────────────────────────────────
/// 18-px square, 1.5-px ink border, fills with ink-primary when complete.
/// Strikethrough text when checked.
class RitualCheckbox extends StatelessWidget {
  final String title;
  final bool done;
  final String? subtitle;
  final VoidCallback? onTap;
  const RitualCheckbox({
    super.key,
    required this.title,
    required this.done,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: AppMotion.short,
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: done ? t.inkPrimary : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: t.inkPrimary, width: 1.5),
              ),
              child: done
                  ? Icon(Icons.check, size: 12, color: t.bgPrimary)
                  : null,
            ),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      color: done ? t.inkTertiary : t.inkPrimary,
                      decoration:
                          done ? TextDecoration.lineThrough : null,
                      decorationColor: t.inkTertiary,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(subtitle!,
                          style: TextStyle(fontSize: 12, color: t.inkTertiary)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── AI line card ────────────────────────────────────────────────────────────
/// Italic Fraunces line in an inset card with a 2-px accent left border.
/// Used for daily AI sentences across the app.
class AiLineCard extends StatelessWidget {
  final String message;
  final String? role; // optional small label above the message ("KOÇ")
  final Color? accent;
  const AiLineCard({
    super.key,
    required this.message,
    this.role,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final c = accent ?? t.accent;
    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s3),
      decoration: BoxDecoration(
        color: t.bgElevated,
        borderRadius: AppRadius.brMd,
        border: Border(left: BorderSide(color: c, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (role != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s1),
              child: Text(role!.toUpperCase(),
                  style: AppTypography.label(color: t.inkTertiary)),
            ),
          Text(
            message,
            style: AppTypography.aiLine(size: 16, color: t.inkPrimary),
          ),
        ],
      ),
    );
  }
}

// ─── Sparkline ───────────────────────────────────────────────────────────────
/// Lightweight 7-day trend renderer (CustomPainter, no fl_chart dep).
/// Last point is solid; intermediates are stroke only.
class Sparkline extends StatelessWidget {
  final List<double> values;
  final Color? color;
  final double height;
  const Sparkline({
    super.key,
    required this.values,
    this.color,
    this.height = 28,
  });

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return SizedBox(height: height);
    }
    final c = color ?? context.lifeos.inkSecondary;
    return SizedBox(
      height: height,
      child: CustomPaint(
        painter: _SparkPainter(values: values, color: c),
        size: Size.infinite,
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  final List<double> values;
  final Color color;
  _SparkPainter({required this.values, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) {
      return;
    }
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final minV = values.reduce((a, b) => a < b ? a : b);
    final range = (maxV - minV).abs() < 0.001 ? 1.0 : maxV - minV;
    final dx = size.width / (values.length - 1);

    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = i * dx;
      final norm = (values[i] - minV) / range;
      final y = size.height - (norm * size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 1.4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Last-point solid dot
    final lastX = (values.length - 1) * dx;
    final lastNorm = (values.last - minV) / range;
    final lastY = size.height - (lastNorm * size.height);
    canvas.drawCircle(
      Offset(lastX, lastY),
      2.5,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _SparkPainter old) =>
      old.values != values || old.color != color;
}

// ─── Empty state ─────────────────────────────────────────────────────────────
/// Minimal monochrome icon + one-sentence message + optional CTA link.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? ctaLabel;
  final VoidCallback? onCta;
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.ctaLabel,
    this.onCta,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.s5, vertical: AppSpace.s7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: t.inkTertiary, size: 24),
          const SizedBox(height: AppSpace.s3),
          Text(message,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14, color: t.inkSecondary, height: 1.5)),
          if (ctaLabel != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s3),
              child: TextButton(
                onPressed: onCta,
                child: Text(ctaLabel!),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Chip ────────────────────────────────────────────────────────────────────
/// Thin-bordered chip, optional leading icon, optional active state.
class AppChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool active;
  final VoidCallback? onTap;
  const AppChip({
    super.key,
    required this.label,
    this.icon,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.s3, vertical: 6),
        decoration: BoxDecoration(
          color: active ? t.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(color: active ? t.accent : t.line, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: active ? t.accent : t.inkSecondary),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: active ? t.accent : t.inkSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Timeline row ────────────────────────────────────────────────────────────
/// Hour on the left (mono), title (serif) + meta (sans) on the right.
/// Domain color border-left tint signals which module owns the event.
class TimelineRow extends StatelessWidget {
  final String time; // HH:mm
  final String title;
  final String? meta;
  final String? trailing; // optional right-side numeric (e.g. +₺420)
  final String domain; // health|finance|education|life|vehicle
  final bool done;
  final bool planned;
  final VoidCallback? onTap;
  const TimelineRow({
    super.key,
    required this.time,
    required this.title,
    required this.domain,
    this.meta,
    this.trailing,
    this.done = false,
    this.planned = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final domainColor = t.domainColor(domain);
    final isPast = done || (!planned);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 56,
              child: Text(
                time,
                style: AppTypography.mono(
                  size: 12,
                  color: planned ? t.inkTertiary : t.inkPrimary,
                ),
              ),
            ),
            // Domain marker
            Container(
              margin: const EdgeInsets.only(top: 4, right: AppSpace.s3),
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: domainColor,
                shape: BoxShape.circle,
              ),
            ),
            // Body
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isPast ? t.inkPrimary : t.inkSecondary,
                    ),
                  ),
                  if (meta != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        meta!,
                        style:
                            TextStyle(fontSize: 12, color: t.inkTertiary),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null)
              Padding(
                padding: const EdgeInsets.only(left: AppSpace.s3),
                child: Text(
                  trailing!,
                  style: AppTypography.mono(
                    size: 13,
                    color: isPast ? t.inkPrimary : t.inkTertiary,
                  ),
                ),
              ),
            if (done)
              Padding(
                padding: const EdgeInsets.only(left: AppSpace.s3),
                child: Icon(Icons.check, size: 14, color: t.success),
              ),
          ],
        ),
      ),
    );
  }
}
