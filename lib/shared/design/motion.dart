import 'package:flutter/material.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';

/// Gümüş Erik motion constants (design system, "Hareket").
///
/// Reduce motion (OS "reduce motion" / accessible navigation / app setting):
/// everything is off except a 150 ms cross-fade. Use [LifeMotion.reduced] to
/// branch, or the helpers below which already do.
class LifeMotion {
  LifeMotion._();

  /// Screen entrance: cards rise [enterOffset] px over [enter], staggered.
  static const Duration enter = Duration(milliseconds: 600);
  static const double enterOffset = 14;
  static const Duration enterStagger = Duration(milliseconds: 80);

  /// Progress bar fills from the left in 1 s; columns grow from the bottom
  /// in 800 ms.
  static const Duration bar = Duration(seconds: 1);
  static const Duration columns = Duration(milliseconds: 800);

  /// Chat page / bottom sheet spring-open.
  static const Duration sheet = Duration(milliseconds: 500);

  /// Press feedback: scale to [pressScale] in [press].
  static const double pressScale = 0.97;
  static const Duration press = Duration(milliseconds: 120);

  /// Tab change cross-fade; also the only motion left in reduce-motion.
  static const Duration tab = Duration(milliseconds: 150);

  /// Background glow drift (continuous, calm).
  static const Duration glowDrift = Duration(seconds: 10);

  static const Curve curve = Curves.easeOutCubic;

  /// True when motion must be reduced (see [AuroraSettings.still]).
  static bool reduced(BuildContext context) => AuroraSettings.still(context);

  /// [full] normally; zero when motion is reduced.
  static Duration of(BuildContext context, Duration full) =>
      reduced(context) ? Duration.zero : full;
}

/// Entrance animation: fades in and rises 14 px over 600 ms, delayed by
/// `index * 80 ms`. With reduce motion: only a 150 ms fade, no offset.
class LifeEnter extends StatefulWidget {
  final Widget child;

  /// Position in a staggered list; delay = index * [LifeMotion.enterStagger].
  final int index;
  const LifeEnter({super.key, required this.child, this.index = 0});

  @override
  State<LifeEnter> createState() => _LifeEnterState();
}

class _LifeEnterState extends State<LifeEnter>
    with SingleTickerProviderStateMixin {
  AnimationController? _c;
  bool _reduced = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = LifeMotion.reduced(context);
    if (_started) return;
    _started = true;
    final delay = _reduced ? 0 : widget.index * 80;
    final dur = _reduced ? LifeMotion.tab : LifeMotion.enter;
    final total = dur + Duration(milliseconds: delay);
    final c = _c = AnimationController(vsync: this, duration: total);
    c.forward();
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c!;
    final delay = _reduced ? 0 : widget.index * 80;
    final dur = _reduced ? LifeMotion.tab : LifeMotion.enter;
    final curve = CurvedAnimation(
      parent: c,
      curve: Interval(
        delay / (delay + dur.inMilliseconds),
        1,
        curve: LifeMotion.curve,
      ),
    );
    return AnimatedBuilder(
      animation: curve,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: curve.value,
        child: Transform.translate(
          offset: Offset(
            0,
            _reduced ? 0 : (1 - curve.value) * LifeMotion.enterOffset,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Press feedback wrapper: scales the child to 97 % in 120 ms while pressed
/// (no scale when motion is reduced). Does not draw anything itself.
class LifePress extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const LifePress({super.key, required this.child, this.onTap});

  @override
  State<LifePress> createState() => _LifePressState();
}

class _LifePressState extends State<LifePress> {
  bool _down = false;
  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final scale = _down && !LifeMotion.reduced(context)
        ? LifeMotion.pressScale
        : 1.0;
    return Listener(
      onPointerDown: widget.onTap == null ? null : (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: scale,
        duration: LifeMotion.press,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
