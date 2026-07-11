// LifeOS shared atoms — 1:1 ports of the components in
// `lifeos2/project/Design System.html`. Every widget here is small,
// pure, and accepts only the data it needs to render — no provider
// look-ups, no theme.of branching, no animation beyond a 200ms fade.

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:lifeos/shared/design/tokens.dart';

// ── PillNav ────────────────────────────────────────────────────────
//
// A horizontal pill row: a "tab bar" without the underline. The active
// pill flips its background to ink-primary; inactive pills sit on
// transparent with secondary ink.

class PillNav extends StatelessWidget {
  final List<String> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const PillNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: LifeTokens.space1),
      child: Row(
        children: List<Widget>.generate(items.length, (i) {
          final active = i == selectedIndex;
          return Padding(
            padding: EdgeInsets.only(right: i == items.length - 1 ? 0 : 6),
            child: _PillButton(
              label: items[i],
              active: active,
              onTap: () => onChanged(i),
            ),
          );
        }),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _PillButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? LifeTokens.inkPrimary : Colors.transparent,
      borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
      child: InkWell(
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            label,
            style: LifeType.body(context).copyWith(
              fontSize: 13,
              color: active ? LifeTokens.bgPrimary : LifeTokens.inkSecondary,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

// ── SyncBadge ──────────────────────────────────────────────────────
//
// 8px coloured pulse + small label. Green = synced, amber = syncing,
// hollow ring = offline.

enum SyncStatus { synced, syncing, offline }

class SyncBadge extends StatelessWidget {
  final SyncStatus status;
  final String? label;

  const SyncBadge({
    super.key,
    this.status = SyncStatus.synced,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    // Offline-first: the global AppShell banner is the single source of truth
    // for real connectivity. Screens pass a hardcoded `synced`, so showing a
    // per-screen "Synced" badge would be misleading (it would claim synced even
    // when offline) — the synced state therefore renders nothing here.
    if (status == SyncStatus.synced && label == null) {
      return const SizedBox.shrink();
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _pulse(),
        const SizedBox(width: 8),
        Text(
          label ?? _defaultLabel(status),
          style: LifeType.caption(context).copyWith(fontSize: 12),
        ),
      ],
    );
  }

  Widget _pulse() {
    switch (status) {
      case SyncStatus.synced:
        return const _Dot(color: LifeTokens.success);
      case SyncStatus.syncing:
        return const _Dot(color: LifeTokens.warning);
      case SyncStatus.offline:
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: LifeTokens.inkTertiary),
          ),
        );
    }
  }

  static String _defaultLabel(SyncStatus s) => switch (s) {
        SyncStatus.synced => 'Synced',
        SyncStatus.syncing => 'Syncing…',
        SyncStatus.offline => 'Offline',
      };
}

class _Dot extends StatelessWidget {
  final Color color;
  final double size;
  const _Dot({required this.color, this.size = 8});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

// ── DomainDot ──────────────────────────────────────────────────────

class DomainDot extends StatelessWidget {
  final LifeDomain domain;
  final double size;
  const DomainDot({super.key, required this.domain, this.size = 8});

  @override
  Widget build(BuildContext context) {
    return _Dot(color: LifeTokens.domain(domain), size: size);
  }
}

// ── MetricRow ──────────────────────────────────────────────────────
//
// Label on the left, mono value on the right with an optional sub
// (e.g. "± 4 vs dün"). Top + bottom 1px hairline make rows feel like
// table rows even when stacked.

class MetricRow extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;
  final bool showTopBorder;
  final bool showBottomBorder;

  const MetricRow({
    super.key,
    required this.label,
    required this.value,
    this.sub,
    this.showTopBorder = true,
    this.showBottomBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          top: showTopBorder
              ? const BorderSide(color: LifeTokens.line)
              : BorderSide.none,
          bottom: showBottomBorder
              ? const BorderSide(color: LifeTokens.line)
              : BorderSide.none,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              label,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkSecondary,
              ),
            ),
          ),
          Text(value, style: LifeType.numInline(context)),
          if (sub != null) ...[
            const SizedBox(width: 8),
            Text(sub!, style: LifeType.numCaption(context)),
          ],
        ],
      ),
    );
  }
}

// ── ProgressLine ───────────────────────────────────────────────────
//
// Slim 4px track. Label · track · percent. Tone defaults to accent
// (terracotta) but can be tinted per category (warning, danger, etc.).

class ProgressLine extends StatelessWidget {
  final String label;
  final double progress; // 0..1
  final String? trailing; // e.g. "68%", "₺820/2.000"
  final Color tone;
  final double width; // override the fixed label width

  const ProgressLine({
    super.key,
    required this.label,
    required this.progress,
    this.trailing,
    this.tone = LifeTokens.accent,
    this.width = 90,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: width,
          child: Text(
            label,
            style: LifeType.caption(context).copyWith(fontSize: 13),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: LifeTokens.bgInset,
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: clamped.toDouble(),
              child: Container(
                decoration: BoxDecoration(
                  color: tone,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 12),
          SizedBox(
            width: 60,
            child: Text(
              trailing!,
              textAlign: TextAlign.right,
              style: LifeType.numCaption(context),
            ),
          ),
        ],
      ],
    );
  }
}

// ── TimelineRow ────────────────────────────────────────────────────
//
// `07:42  Maaş ödemesi               +₺18.500`
// Three columns: 70px time · flexible body · trailing value.
// `dim` greys everything to indicate a "planned" or unfinished entry.

class TimelineRow extends StatelessWidget {
  final String time;
  final String title;
  final String? detail;
  final String? trailing;
  final bool dim;
  final bool done;
  final bool showTopBorder;
  final bool showBottomBorder;
  final Color? trailingColor;

  const TimelineRow({
    super.key,
    required this.time,
    required this.title,
    this.detail,
    this.trailing,
    this.dim = false,
    this.done = false,
    this.showTopBorder = true,
    this.showBottomBorder = false,
    this.trailingColor,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = dim
        ? LifeTokens.inkTertiary
        : (done ? LifeTokens.inkSecondary : LifeTokens.inkPrimary);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          top: showTopBorder
              ? const BorderSide(color: LifeTokens.line)
              : BorderSide.none,
          bottom: showBottomBorder
              ? const BorderSide(color: LifeTokens.line)
              : BorderSide.none,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(time, style: LifeType.numCaption(context)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.fraunces(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: titleColor,
                    height: 1.3,
                  ),
                ),
                if (detail != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    detail!,
                    style: LifeType.caption(context).copyWith(
                      color: dim
                          ? LifeTokens.inkTertiary
                          : LifeTokens.inkSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 16),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                trailing!,
                style: LifeType.numInline(context).copyWith(
                  fontSize: 13,
                  color: trailingColor ??
                      (dim
                          ? LifeTokens.inkTertiary
                          : LifeTokens.inkSecondary),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── AiCard ─────────────────────────────────────────────────────────
//
// Quoted-style block with a 2px accent line on the left edge.
// Italic serif body. Used wherever the AI "speaks".

class AiCard extends StatelessWidget {
  final String body;
  final String? roleTag; // e.g. "AI · BUGÜN"
  const AiCard({super.key, required this.body, this.roleTag});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(4),
          bottomRight: Radius.circular(4),
        ),
        border: Border(
          left: BorderSide(color: LifeTokens.accent, width: 2),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // EU AI Act Art.50 / Apple 5.1.2(i) / Play GenAI transparency:
              // every AiCard (the surface where the on-device AI "speaks")
              // carries an always-present AI-generated marker. "AI" is kept
              // literal on purpose — a universal abbreviation, not prose.
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: LifeTokens.accentSoft,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text('AI',
                    style: LifeType.caption(context).copyWith(
                      color: LifeTokens.accent,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    )),
              ),
              if (roleTag != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child:
                      Text(roleTag!, style: LifeType.sectionLabel(context)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(body, style: LifeType.aiVoice(context)),
        ],
      ),
    );
  }
}

// ── RitualCheckbox ─────────────────────────────────────────────────
//
// Single-line "do today" item. Tap the row anywhere to toggle.

class RitualCheckbox extends StatelessWidget {
  final String label;
  final bool done;
  final ValueChanged<bool> onChanged;
  final bool showTopBorder;
  final bool showBottomBorder;

  const RitualCheckbox({
    super.key,
    required this.label,
    required this.done,
    required this.onChanged,
    this.showTopBorder = true,
    this.showBottomBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!done),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            top: showTopBorder
                ? const BorderSide(color: LifeTokens.line)
                : BorderSide.none,
            bottom: showBottomBorder
                ? const BorderSide(color: LifeTokens.line)
                : BorderSide.none,
          ),
        ),
        child: Row(
          children: [
            _CheckBox(done: done),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: LifeType.body(context).copyWith(
                  fontSize: 14,
                  color: done
                      ? LifeTokens.inkTertiary
                      : LifeTokens.inkPrimary,
                  decoration:
                      done ? TextDecoration.lineThrough : TextDecoration.none,
                  decorationColor: LifeTokens.inkTertiary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckBox extends StatelessWidget {
  final bool done;
  const _CheckBox({required this.done});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: done ? LifeTokens.inkPrimary : Colors.transparent,
        border: Border.all(
          color: done ? LifeTokens.inkPrimary : LifeTokens.inkTertiary,
        ),
        borderRadius: BorderRadius.circular(3),
      ),
      child: done
          ? const Icon(Icons.check, size: 10, color: LifeTokens.bgPrimary)
          : null,
    );
  }
}

// ── EmptyState ─────────────────────────────────────────────────────

class EmptyState extends StatelessWidget {
  final String message;
  final String? cta;
  final VoidCallback? onCta;
  final IconData? icon;
  const EmptyState({
    super.key,
    required this.message,
    this.cta,
    this.onCta,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: Column(
        children: [
          if (icon != null) ...[
            Icon(icon, color: LifeTokens.inkTertiary, size: 24),
            const SizedBox(height: 16),
          ],
          Text(
            message,
            textAlign: TextAlign.center,
            style: LifeType.body(context).copyWith(
              fontSize: 14,
              color: LifeTokens.inkSecondary,
            ),
          ),
          if (cta != null && onCta != null) ...[
            const SizedBox(height: 4),
            InkWell(
              onTap: onCta,
              borderRadius: BorderRadius.circular(LifeTokens.radiusSm),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Align(
                    alignment: Alignment.center,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      cta!,
                      style: LifeType.body(context).copyWith(
                        fontSize: 13,
                        color: LifeTokens.accent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── ChipAtom ───────────────────────────────────────────────────────

class ChipAtom extends StatelessWidget {
  final String label;
  final bool accent;
  final VoidCallback? onTap;
  final IconData? leading;
  const ChipAtom({
    super.key,
    required this.label,
    this.accent = false,
    this.onTap,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LifeTokens.bgPrimary,
      borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(
              color: accent ? LifeTokens.accent : LifeTokens.line,
            ),
            borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[
                Icon(
                  leading,
                  size: 14,
                  color:
                      accent ? LifeTokens.accent : LifeTokens.inkSecondary,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: LifeType.body(context).copyWith(
                  fontSize: 13,
                  color:
                      accent ? LifeTokens.accent : LifeTokens.inkSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Buttons ────────────────────────────────────────────────────────

enum LifeButtonStyle { primary, accent, ghost, danger }

class LifeButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final LifeButtonStyle style;
  final IconData? icon;

  const LifeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = LifeButtonStyle.primary,
    this.icon,
  });

  factory LifeButton.accent({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
  }) {
    return LifeButton(
      key: key,
      label: label,
      onPressed: onPressed,
      style: LifeButtonStyle.accent,
      icon: icon,
    );
  }

  factory LifeButton.ghost({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
  }) {
    return LifeButton(
      key: key,
      label: label,
      onPressed: onPressed,
      style: LifeButtonStyle.ghost,
      icon: icon,
    );
  }

  /// Destructive/danger action (delete, reset, sign out) — terracotta-danger
  /// fill. Use for the confirming button of an irreversible action.
  factory LifeButton.danger({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
  }) {
    return LifeButton(
      key: key,
      label: label,
      onPressed: onPressed,
      style: LifeButtonStyle.danger,
      icon: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    final (bg, fg, border) = switch (style) {
      LifeButtonStyle.primary => (
          LifeTokens.inkPrimary,
          LifeTokens.bgPrimary,
          LifeTokens.inkPrimary,
        ),
      LifeButtonStyle.accent => (
          LifeTokens.accent,
          LifeTokens.onAccent,
          LifeTokens.accent,
        ),
      LifeButtonStyle.ghost => (
          Colors.transparent,
          LifeTokens.inkPrimary,
          Colors.transparent,
        ),
      LifeButtonStyle.danger => (
          LifeTokens.danger,
          LifeTokens.onAccent,
          LifeTokens.danger,
        ),
    };

    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
              border: Border.all(color: border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: fg),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: LifeType.body(context).copyWith(
                    fontSize: 13,
                    color: fg,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Sparkline ──────────────────────────────────────────────────────
//
// Tiny inline line chart. Designed to live next to a label / number
// in the same row — fixed height 24, full width consumed.

class Sparkline extends StatelessWidget {
  final List<double> values;
  final Color color;
  final double strokeWidth;
  final double? height;
  const Sparkline({
    super.key,
    required this.values,
    this.color = LifeTokens.inkPrimary,
    this.strokeWidth = 1.2,
    this.height = 24,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: CustomPaint(
        size: Size.infinite,
        painter: _SparklinePainter(
          values: values,
          color: color,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> values;
  final Color color;
  final double strokeWidth;
  _SparklinePainter({
    required this.values,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    var minV = values.first;
    var maxV = values.first;
    for (final v in values) {
      if (v < minV) minV = v;
      if (v > maxV) maxV = v;
    }
    final range = (maxV - minV).abs() < 1e-9 ? 1.0 : (maxV - minV);
    final stepX = size.width / (values.length - 1);
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = i * stepX;
      final norm = (values[i] - minV) / range;
      final y = size.height - norm * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);

    // Trailing dot
    final lastX = (values.length - 1) * stepX;
    final lastY = size.height - ((values.last - minV) / range) * size.height;
    canvas.drawCircle(
      Offset(lastX, lastY),
      math.max(1.6, strokeWidth + 0.6),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.values != values ||
      old.color != color ||
      old.strokeWidth != strokeWidth;
}

// ── Bottom tab bar ─────────────────────────────────────────────────
//
// Four equal-width text-tabs at the foot of every page. No icons.
// Each tab pairs an `id` with a `label`. The active tab is ink-primary;
// the rest are tertiary.

class BottomTabItem {
  final String id;
  final String label;
  const BottomTabItem(this.id, this.label);
}

class LifeBottomTabBar extends StatelessWidget {
  final List<BottomTabItem> items;
  final String selectedId;
  final ValueChanged<String> onChanged;

  const LifeBottomTabBar({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        border: Border(top: BorderSide(color: LifeTokens.line)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: items.map((it) {
          final active = it.id == selectedId;
          return Expanded(
            child: Semantics(
              button: true,
              selected: active,
              label: it.label,
              child: InkWell(
                onTap: () => onChanged(it.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Center(
                    child: Text(
                      it.label,
                      style: LifeType.body(context).copyWith(
                        fontSize: 13,
                        fontWeight:
                            active ? FontWeight.w600 : FontWeight.w400,
                        color: active
                            ? LifeTokens.inkPrimary
                            : LifeTokens.inkTertiary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Top bar ────────────────────────────────────────────────────────

class LifeTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String? leftLabel; // e.g. "Çar 13 May · sis"
  final SyncStatus? sync;
  final List<Widget>? trailing;
  final bool showBack;

  const LifeTopBar({
    super.key,
    this.leftLabel,
    this.sync,
    this.trailing,
    this.showBack = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(54);

  @override
  Widget build(BuildContext context) {
    final canPop = showBack || Navigator.of(context).canPop();
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        border: Border(bottom: BorderSide(color: LifeTokens.line)),
      ),
      child: Row(
        children: [
          if (canPop) ...[
            InkWell(
              onTap: () => Navigator.of(context).maybePop(),
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Icon(Icons.arrow_back_ios_new,
                    size: 16, color: LifeTokens.inkPrimary),
              ),
            ),
            const SizedBox(width: 8),
          ],
          if (leftLabel != null)
            Expanded(
              child: Text(
                leftLabel!,
                style: LifeType.caption(context).copyWith(fontSize: 12),
              ),
            )
          else
            const Spacer(),
          if (sync != null) ...[
            SyncBadge(status: sync!),
            const SizedBox(width: 12),
          ],
          if (trailing != null) ...trailing!,
        ],
      ),
    );
  }
}

// ── Page scaffold ─────────────────────────────────────────────────
//
// Default page shell every Claude-Design screen uses. Provides the warm
// paper background, top bar, optional bottom tab bar, safe area, and a
// consistent 20px horizontal gutter.

class LifePageScaffold extends StatelessWidget {
  final Widget child;
  final LifeTopBar? topBar;
  final Widget? bottomBar;
  final Widget? floatingAction;
  const LifePageScaffold({
    super.key,
    required this.child,
    this.topBar,
    this.bottomBar,
    this.floatingAction,
  });

  @override
  Widget build(BuildContext context) {
    // Column-based layout avoids Scaffold's quirky AppBar/bottomNavigationBar
    // sizing when nested inside a ShellRoute. Top + body + bottom render at
    // their intrinsic sizes inside a single SafeArea.
    return Scaffold(
      backgroundColor: LifeTokens.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            ?topBar,
            Expanded(child: child),
            ?bottomBar,
          ],
        ),
      ),
      floatingActionButton: floatingAction,
    );
  }
}
