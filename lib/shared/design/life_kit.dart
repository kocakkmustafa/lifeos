import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:lifeos/shared/chat_entry/chat_entry_request.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/motion.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Gümüş Erik component kit (LIFE-UI-00). Components only: screens adopt
/// them in LIFE-UI-01..07. Everything reads colors from [LifePalette], sizes
/// from the design system, and respects reduce-glass / high-contrast /
/// reduce-motion through [AuroraSettings].
///
/// Cheat sheet:
///  * [LifeCard]       list card, translucent, no blur, radius 20
///  * [LifeHeroCard]   at most one per screen, real blur 24, radius 24
///  * [LifeGlass]      the raw glass layer (aurora_glass.dart)
///  * [LifeBar]        8 px pill progress bar, gradient fill
///  * [LifeChip]       pill with a >= 48 dp touch target
///  * [LifeRow]        >= 56 dp list row with hairline divider
///  * [LifeDock]       64 dp bottom dock (Bugün · Keşfet · logo · İçgörü · Ben)
///  * [LifeLogoButton] 48 dp centre button of the dock
///  * [LifeChatLink]   logo row "Sohbette ekle / değiştir / ..." -> /chat
///  * [LifeInsightCard] plum-soft insight card with label
///  * [LifeColumnChart] column chart, copper highlight, dashed target

/// Minimum touch target in dp (A11Y-03b).
const double kLifeTouchTarget = 48;

/// Dock metrics from the design system.
const double kLifeDockHeight = 64;
const double kLifeDockRadius = 32;
const double kLifeLogoSize = 48;

// ── LifeCard ────────────────────────────────────────────────────────

/// Translucent list card: no blur, radius 20, soft border. Optional title
/// (15/600). Put [LifeRow]s inside for lists. Never place it on top of
/// another glass.
class LifeCard extends StatelessWidget {
  final String? title;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  const LifeCard({
    super.key,
    this.title,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final body = title == null
        ? child
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title!, style: LifeType.cardTitle(context)),
              const SizedBox(height: 8),
              child,
            ],
          );
    return LifePress(
      onTap: onTap,
      child: LifeGlass(
        level: GlassLevel.card,
        padding: padding,
        onTap: onTap,
        child: SizedBox(width: double.infinity, child: body),
      ),
    );
  }
}

// ── LifeHeroCard ────────────────────────────────────────────────────

/// One stat shown in a [LifeHeroCard] footer.
class LifeHeroStat {
  final String label;
  final String value;
  const LifeHeroStat(this.label, this.value);
}

/// The screen's single hero: real glass (blur 24), radius 24. Label 12
/// uppercase, big number 40/600, sub line, optional progress bar and 2-3
/// mini values.
class LifeHeroCard extends StatelessWidget {
  final String label;
  final String value;
  final String? caption;

  /// 0..1; null hides the bar.
  final double? progress;
  final List<LifeHeroStat> stats;
  final bool animateBar;
  const LifeHeroCard({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.progress,
    this.stats = const [],
    this.animateBar = false,
  });

  @override
  Widget build(BuildContext context) {
    assert(stats.length <= 3, 'LifeHeroCard shows at most 3 stats');
    return LifeGlass(
      level: GlassLevel.hero,
      borderRadius: BorderRadius.circular(LifeTokens.radiusHero),
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LifeType.upperOf(context, label),
              style: LifeType.label(context),
            ),
            const SizedBox(height: 8),
            Text(value, style: LifeType.hero(context)),
            if (caption != null) ...[
              const SizedBox(height: 6),
              Text(caption!, style: LifeType.caption(context)),
            ],
            if (progress != null) ...[
              const SizedBox(height: 16),
              LifeBar(value: progress!, animate: animateBar),
            ],
            if (stats.isNotEmpty) ...[
              const SizedBox(height: 16),
              // Large text: stats stack vertically instead of three squeezed
              // columns.
              if (MediaQuery.textScalerOf(context).scale(16) / 16 >= 1.5)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < stats.length; i++) ...[
                      if (i > 0) const SizedBox(height: 10),
                      _statCell(context, stats[i]),
                    ],
                  ],
                )
              else
                Row(
                  children: [
                    for (final s in stats)
                      Expanded(child: _statCell(context, s)),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statCell(BuildContext context, LifeHeroStat s) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        s.value,
        style: LifeType.numInline(
          context,
        ).copyWith(fontWeight: FontWeight.w600),
      ),
      Text(s.label, style: LifeType.caption(context)),
    ],
  );
}

// ── LifeBar ─────────────────────────────────────────────────────────

/// 8 px pill progress bar. Track rgba(21,23,28,.07) / rgba(255,255,255,.08);
/// fill is the 3-stop gradient (blue, plum, copper) with a soft glow. Pass
/// [tone] for a solid color. With [animate] it fills from the left in 1 s
/// (instant under reduce motion). Exposes the percent to semantics.
class LifeBar extends StatelessWidget {
  /// Progress, clamped to 0..1.
  final double value;
  final Color? tone;
  final bool animate;
  final String? semanticLabel;
  const LifeBar({
    super.key,
    required this.value,
    this.tone,
    this.animate = false,
    this.semanticLabel,
  });

  static const double height = 8;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final v = value.clamp(0.0, 1.0);
    final solid = AuroraSettings.solid(context);
    final stops = p.barGradient;
    Widget fill(double f) => FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: f,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tone,
          gradient: tone == null ? LinearGradient(colors: stops) : null,
          borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
          boxShadow: solid
              ? null
              : [
                  BoxShadow(
                    color: (tone ?? stops[1]).withValues(alpha: .35),
                    blurRadius: 6,
                  ),
                ],
        ),
        child: const SizedBox(height: height),
      ),
    );
    final duration = LifeMotion.of(context, LifeMotion.bar);
    return Semantics(
      label: semanticLabel,
      value: lifePercent(v * 100),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: p.barTrack,
            borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
          ),
          child: SizedBox(
            height: height,
            child: animate && duration > Duration.zero
                ? TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: v),
                    duration: duration,
                    curve: LifeMotion.curve,
                    builder: (_, f, _) => fill(f),
                  )
                : fill(v),
          ),
        ),
      ),
    );
  }
}

// ── LifeChip ────────────────────────────────────────────────────────

/// Pill chip. The visible pill is compact, the touch target is at least
/// 48 x 48 dp. [selected] uses the soft plum fill.
class LifeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  const LifeChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final ink = selected ? p.accentText : p.inkSecondary;
    return Semantics(
      button: onTap != null,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: kLifeTouchTarget,
              minWidth: kLifeTouchTarget,
            ),
            child: Center(
              widthFactor: 1,
              child: AnimatedContainer(
                duration: LifeMotion.tab,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: selected ? p.accentSoft : p.glassCard,
                  border: Border.all(color: selected ? p.accent : p.line),
                  borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 16, color: ink),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: LifeType.caption(context).copyWith(
                          color: ink,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── LifeRow ─────────────────────────────────────────────────────────

/// List row: at least 56 dp tall, title (+ optional subtitle), on the right
/// either [value] text, a custom [trailing], or a chevron when tappable.
/// [divider] draws the hairline below.
class LifeRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool divider;

  /// [trailing] stands under the title when the room left beside it is too
  /// narrow: for a control with words, which has no fixed width.
  final bool trailingBelowWhenNarrow;
  const LifeRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
    this.divider = true,
    this.trailingBelowWhenNarrow = false,
  });

  static const double minHeight = 56;

  /// From this text scale the value may drop under the title.
  static const double _stackScale = 1.3;

  bool _valueWrapsBelow(BuildContext context, double maxWidth) {
    final scaler = MediaQuery.textScalerOf(context);
    if (scaler.scale(16) / 16 < _stackScale) return false;
    double width(String s, TextStyle style) {
      final tp = TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = tp.width;
      tp.dispose();
      return w;
    }

    final titleW = width(title, LifeType.body(context));
    final valueW = width(
      value!,
      LifeType.numInline(context).copyWith(fontWeight: FontWeight.w600),
    );
    return titleW + 12 + valueW > maxWidth;
  }

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final end =
        trailing ??
        (value != null
            ? Text(
                value!,
                style: LifeType.numInline(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              )
            : (onTap != null
                  ? Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: p.inkSecondary,
                    )
                  : null));
    return InkWell(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: LayoutBuilder(
              builder: (context, box) {
                final titleBlock = Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: LifeType.body(context)),
                    if (subtitle != null)
                      Text(subtitle!, style: LifeType.caption(context)),
                  ],
                );
                if (trailing != null && trailingBelowWhenNarrow) {
                  return _BesideOrBelow(
                    textDirection: Directionality.of(context),
                    children: [titleBlock, trailing!],
                  );
                }
                if (trailing == null &&
                    value != null &&
                    _valueWrapsBelow(context, box.maxWidth)) {
                  // Large text: title and value do not fit side by side;
                  // the value drops under the title instead of squeezing it.
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [titleBlock, const SizedBox(height: 4), end!],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: titleBlock),
                    if (end != null) ...[const SizedBox(width: 12), end],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Two children: the second stands beside the first, as in a row with the
/// first expanded, while it leaves the first room for its longest word (or
/// half of the width). Otherwise it stands under the first. The measured
/// widths decide, not the text size.
class _BesideOrBelow extends MultiChildRenderObjectWidget {
  final TextDirection textDirection;
  const _BesideOrBelow({required this.textDirection, required super.children});

  @override
  _RenderBesideOrBelow createRenderObject(BuildContext context) =>
      _RenderBesideOrBelow(textDirection);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderBesideOrBelow renderObject,
  ) {
    renderObject.textDirection = textDirection;
  }
}

class _BesideOrBelowData extends ContainerBoxParentData<RenderBox> {}

class _RenderBesideOrBelow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BesideOrBelowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BesideOrBelowData> {
  _RenderBesideOrBelow(this._textDirection);

  static const double _gap = 12;
  static const double _gapBelow = 4;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BesideOrBelowData) {
      child.parentData = _BesideOrBelowData();
    }
  }

  ({Size size, Offset first, Offset second}) _place(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final first = firstChild!;
    final second = lastChild!;
    final width = constraints.maxWidth;
    final end = layoutChild(second, BoxConstraints(maxWidth: width));
    final need = math.min(
      first.getMinIntrinsicWidth(double.infinity),
      width / 2,
    );
    final beside = end.width + _gap + need <= width;
    final title = layoutChild(
      first,
      BoxConstraints.tightFor(width: beside ? width - _gap - end.width : width),
    );
    final height = beside
        ? math.max(title.height, end.height)
        : title.height + _gapBelow + end.height;
    // The x of a child at the start or at the end of the line.
    final rtl = _textDirection == TextDirection.rtl;
    double atStart(double childWidth) => rtl ? width - childWidth : 0;
    double atEnd(double childWidth) => rtl ? 0 : width - childWidth;
    return (
      size: constraints.constrain(Size(width, height)),
      first: Offset(
        atStart(title.width),
        beside ? (height - title.height) / 2 : 0,
      ),
      second: beside
          ? Offset(atEnd(end.width), (height - end.height) / 2)
          : Offset(atStart(end.width), title.height + _gapBelow),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _place(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final placed = _place(constraints, ChildLayoutHelper.layoutChild);
    (firstChild!.parentData! as _BesideOrBelowData).offset = placed.first;
    (lastChild!.parentData! as _BesideOrBelowData).offset = placed.second;
    size = placed.size;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

// ── LifeDock ────────────────────────────────────────────────────────

/// One dock tab.
class LifeDockItem {
  final String id;
  final String label;
  final IconData icon;
  const LifeDockItem(this.id, this.label, this.icon);
}

/// Centre button of the dock: 48 dp, opens the chat. [child] replaces the
/// default mark (the real LifeOS logo arrives with UI-01).
class LifeLogoButton extends StatelessWidget {
  final VoidCallback? onTap;
  final String semanticLabel;
  final Widget? child;
  const LifeLogoButton({
    super.key,
    required this.semanticLabel,
    this.onTap,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    return LifePress(
      onTap: onTap,
      child: Semantics(
        button: true,
        label: semanticLabel,
        excludeSemantics: true,
        onTap: onTap,
        child: SizedBox(
          width: kLifeLogoSize,
          height: kLifeLogoSize,
          child: Material(
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            color: p.accent,
            child: InkWell(
              onTap: onTap,
              child: Center(
                child:
                    child ??
                    Text(
                      'L',
                      style: LifeType.h2(context).copyWith(color: p.onAccent),
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom dock: ONE glass (blur 28), 64 dp tall, 32 radius. Layout is
/// `[item0] [item1] [logo 48 dp] [item2] [item3]`. Exactly four items.
/// Hide it yourself while the chat is open.
class LifeDock extends StatelessWidget {
  final List<LifeDockItem> items;
  final String selectedId;
  final ValueChanged<String> onChanged;
  final VoidCallback onLogoTap;
  final String logoLabel;
  final Widget? logo;
  const LifeDock({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onChanged,
    required this.onLogoTap,
    this.logoLabel = 'LifeOS',
    this.logo,
  }) : assert(items.length == 4);

  @override
  Widget build(BuildContext context) {
    Widget tab(LifeDockItem it) => Expanded(
      child: _DockTab(
        item: it,
        selected: it.id == selectedId,
        onTap: () => onChanged(it.id),
      ),
    );
    return SizedBox(
      height: kLifeDockHeight,
      child: LifeGlass(
        level: GlassLevel.dock,
        borderRadius: BorderRadius.circular(kLifeDockRadius),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            tab(items[0]),
            tab(items[1]),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: LifeLogoButton(
                semanticLabel: logoLabel,
                onTap: onLogoTap,
                child: logo,
              ),
            ),
            tab(items[2]),
            tab(items[3]),
          ],
        ),
      ),
    );
  }
}

class _DockTab extends StatelessWidget {
  final LifeDockItem item;
  final bool selected;
  final VoidCallback onTap;
  const _DockTab({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final ink = selected ? p.accentText : p.inkSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: ink),
                duration: LifeMotion.tab,
                builder: (_, c, _) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.icon, size: 22, color: c),
                    Text(
                      item.label,
                      maxLines: 1,
                      softWrap: false,
                      style: LifeType.caption(context).copyWith(
                        fontSize: 12,
                        height: 1.2,
                        color: c,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── LifeFlatTopBar ──────────────────────────────────────────────────

/// Flat top bar (LIFE-UI-02): plain ground color plus a hairline, never
/// glass, never turns into glass on scroll. Back button is a 48 dp target;
/// [trailing] sits on the right (PREMIUM / DENEME label, segmented picker).
class LifeFlatTopBar extends StatelessWidget {
  final String? title;
  final bool showBack;
  final VoidCallback? onBack;
  final String? backLabel;
  final Widget? trailing;
  const LifeFlatTopBar({
    super.key,
    this.title,
    this.showBack = true,
    this.onBack,
    this.backLabel,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    // At large text a wide trailing chip would leave the title too little room
    // to be read whole: the chip then takes a line of its own.
    final large = MediaQuery.textScalerOf(context).scale(16) / 16 >= 1.5;
    final below = large && title != null && trailing != null;
    final row = Row(
      children: [
        if (showBack)
          IconButton(
            tooltip:
                backLabel ??
                MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            constraints: const BoxConstraints(
              minWidth: kLifeTouchTarget,
              minHeight: kLifeTouchTarget,
            ),
            icon: Icon(Icons.arrow_back, size: 20, color: p.inkPrimary),
          )
        else
          const SizedBox(width: 12),
        if (title != null)
          Expanded(
            child: Text(
              title!,
              // More lines at large text, but never so many that the bar
              // takes the screen from the page below it.
              maxLines: large ? 4 : 2,
              overflow: TextOverflow.ellipsis,
              style: LifeType.h2(context),
            ),
          )
        else
          const Spacer(),
        // A wide trailing chip may take at most a little over half of the
        // bar; its label wraps instead of overflowing.
        if (trailing != null && !below)
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * .55,
            ),
            child: trailing,
          ),
        const SizedBox(width: 8),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.bgPrimary,
        border: Border(bottom: BorderSide(color: p.line)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: below
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [row, trailing!],
                )
              : row,
        ),
      ),
    );
  }
}

// ── LifeBrandMark ───────────────────────────────────────────────────

/// Static brand mark for entry screens (login, welcome): the same plum disc
/// as the dock's centre button, but not interactive and with no breathing.
class LifeBrandMark extends StatelessWidget {
  final double size;
  const LifeBrandMark({super.key, this.size = kLifeLogoSize});

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
        child: Text(
          'L',
          // A drawing inside a disc of fixed size, not text to read.
          textScaler: TextScaler.noScaling,
          style: LifeType.h2(context).copyWith(color: p.onAccent),
        ),
      ),
    );
  }
}

// ── LifeChatLink ────────────────────────────────────────────────────

/// "Ekranlar gösterir, sohbet yazar" (LIFE-UI-03): every screen that used to
/// have a manual input shows this one uniform row instead. Logo, a verb
/// phrase ("Sohbette ekle", "Sohbette değiştir", "Sohbette yanıtla",
/// "Sohbette düzelt") and a chevron; taps open the full page chat (`/chat`).
/// A 56 dp row, so the touch target is well above 48 dp.
class LifeChatLink extends StatelessWidget {
  final String label;

  /// Test / special routes; defaults to the one way into the chat (L2-086,
  /// [ChatEntryPort]) with the area of the screen the link sits on.
  final VoidCallback? onTap;
  const LifeChatLink({super.key, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap ?? () => ChatEntryPort.openFromScreen(context),
      child: LifeCard(
        key: const ValueKey('life-chat-link'),
        padding: EdgeInsets.zero,
        onTap: onTap ?? () => ChatEntryPort.openFromScreen(context),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: LifeRow.minHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const LifeBrandMark(size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: LifeType.body(context).copyWith(
                      color: p.accentText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: p.accentText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── LifeInsightCard ─────────────────────────────────────────────────

/// Insight card: plum-soft ground, bulb icon, 12 pt uppercase tag
/// (İÇGÖRÜ / ÖNERİ / BAĞLANTI / BU DEĞER) and 15 pt text. Optional footer
/// widgets (confidence, day count, actions) go in [footer].
class LifeInsightCard extends StatelessWidget {
  final String tag;
  final String text;
  final Widget? footer;
  const LifeInsightCard({
    super.key,
    required this.tag,
    required this.text,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.accentSoft,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 18,
                color: p.accentText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  LifeType.upperOf(context, tag),
                  style: LifeType.label(context).copyWith(color: p.accentText),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(text, style: LifeType.body(context)),
          if (footer != null) ...[const SizedBox(height: 10), footer!],
        ],
      ),
    );
  }
}

// ── LifeColumnChart ─────────────────────────────────────────────────

/// Column chart: 8 px rounded columns, the highlighted one in copper, an
/// optional dashed target line, one label per column. When the values sit in
/// a narrow band the baseline is shifted so the difference is visible. The
/// last 7 days end with today: pass labels oldest -> newest and
/// `highlight: values.length - 1`. Exposes a text description to semantics
/// (role image); the color is never the only signal because every column has
/// a label and a value line.
class LifeColumnChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;

  /// Index drawn in copper (default: last = today).
  final int? highlight;

  /// Dashed target line value, same unit as [values].
  final double? target;
  final double height;

  /// Screen-reader description (required: charts are images).
  final String semanticLabel;
  const LifeColumnChart({
    super.key,
    required this.values,
    required this.labels,
    required this.semanticLabel,
    this.highlight,
    this.target,
    this.height = 120,
  });

  @override
  Widget build(BuildContext context) {
    assert(values.length == labels.length);
    final p = LifePalette.of(context);
    final hi = highlight ?? values.length - 1;
    final all = [...values, ?target];
    final maxV = all.isEmpty ? 1.0 : all.reduce((a, b) => a > b ? a : b);
    final minV = all.isEmpty ? 0.0 : all.reduce((a, b) => a < b ? a : b);
    // Narrow band: lift the baseline to 60 % of the minimum so differences
    // show; wide band keeps a zero baseline.
    final lift = maxV > 0 && minV > 0 && (maxV - minV) / maxV < .35;
    final base = lift ? minV * .6 : 0.0;
    final span = (maxV - base) <= 0 ? 1.0 : (maxV - base);
    final dur = LifeMotion.of(context, LifeMotion.columns);
    Widget bars(double grow) => Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < values.length; i++)
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor:
                    ((values[i] - base) / span).clamp(.02, 1.0) * grow,
                child: Container(
                  width: 16,
                  decoration: BoxDecoration(
                    color: i == hi ? p.copper : p.accent.withValues(alpha: .45),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    final area = dur > Duration.zero
        ? TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: dur,
            curve: LifeMotion.curve,
            builder: (_, g, _) => bars(g),
          )
        : bars(1);
    return Semantics(
      container: true,
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Column(
          children: [
            SizedBox(
              height: height,
              child: Stack(
                children: [
                  Positioned.fill(child: area),
                  if (target != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom:
                          height * ((target! - base) / span).clamp(0.0, 1.0),
                      child: CustomPaint(
                        size: const Size(double.infinity, 1),
                        painter: _DashPainter(
                          p.inkSecondary.withValues(alpha: .7),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                for (var i = 0; i < labels.length; i++)
                  Expanded(
                    child: Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: LifeType.numCaption(context).copyWith(
                        color: i == hi ? p.copperText : p.inkSecondary,
                        fontWeight: i == hi ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  final Color color;
  const _DashPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

// ── LifeScreenScaffold ──────────────────────────────────────────────

/// Gümüş Erik screen shell (LIFE-UI-03): aurora ground, safe area, the flat
/// top bar ([LifeFlatTopBar]) and the body. Dock-section screens pass
/// `showBack: false`. Bottom safe-area includes the dock (AppShell injects it
/// into `MediaQuery.padding`).
class LifeScreenScaffold extends StatelessWidget {
  final String title;
  final bool showBack;
  final Widget? trailing;
  final Widget child;
  const LifeScreenScaffold({
    super.key,
    required this.title,
    required this.child,
    this.showBack = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      body: AuroraBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              LifeFlatTopBar(
                title: title,
                showBack: showBack && Navigator.of(context).canPop(),
                trailing: trailing,
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}
