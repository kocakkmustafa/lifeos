import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/glass_button.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';

// ══════════════════════════════════════════════════════════════════════════
// Protocol catalog
// ══════════════════════════════════════════════════════════════════════════

enum BreathPhase { inhale, holdIn, exhale, holdOut }

extension _BreathPhaseX on BreathPhase {
  String get label {
    switch (this) {
      case BreathPhase.inhale:
        return 'Nefes al';
      case BreathPhase.holdIn:
        return 'Tut';
      case BreathPhase.exhale:
        return 'Nefes ver';
      case BreathPhase.holdOut:
        return 'Tut';
    }
  }
}

class BreathProtocol {
  final String id;
  final String name;
  final String tagline;
  final String description;
  final int inhaleSec;
  final int holdInSec;
  final int exhaleSec;
  final int holdOutSec;
  final int defaultCycles;
  final Color accent;
  final IconData icon;

  const BreathProtocol({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.inhaleSec,
    required this.holdInSec,
    required this.exhaleSec,
    required this.holdOutSec,
    required this.defaultCycles,
    required this.accent,
    required this.icon,
  });

  int get cycleSec => inhaleSec + holdInSec + exhaleSec + holdOutSec;
  Duration totalDuration(int cycles) => Duration(seconds: cycleSec * cycles);

  String get pattern {
    final parts = <int>[inhaleSec, holdInSec, exhaleSec, holdOutSec];
    return parts.map((p) => p.toString()).join('-');
  }
}

const _protocols = <BreathProtocol>[
  BreathProtocol(
    id: 'box',
    name: 'Box Breathing',
    tagline: 'Sakinleşme · odaklanma',
    description:
        'Navy SEAL\'lerin stres altında kullandığı 4-4-4-4 ritmi. Sempatik sinir sistemini yatıştırır, net bir zihin sağlar.',
    inhaleSec: 4,
    holdInSec: 4,
    exhaleSec: 4,
    holdOutSec: 4,
    defaultCycles: 10,
    accent: GlassTheme.primary,
    icon: Icons.crop_square_rounded,
  ),
  BreathProtocol(
    id: '478',
    name: '4-7-8',
    tagline: 'Uyku · anksiyete',
    description:
        'Dr. Andrew Weil protokolü. 4 saniye al, 7 saniye tut, 8 saniye ver. Parasempatik moda hızlı geçiş; uykudan önce ideal.',
    inhaleSec: 4,
    holdInSec: 7,
    exhaleSec: 8,
    holdOutSec: 0,
    defaultCycles: 4,
    accent: GlassTheme.secondary,
    icon: Icons.bedtime_rounded,
  ),
  BreathProtocol(
    id: 'coherent',
    name: 'Coherent (5-5)',
    tagline: 'HRV · denge',
    description:
        'Dakikada 6 nefes (5 al / 5 ver). Heart-rate variability\'i optimize eder, duygusal dengeyi güçlendirir.',
    inhaleSec: 5,
    holdInSec: 0,
    exhaleSec: 5,
    holdOutSec: 0,
    defaultCycles: 12,
    accent: GlassTheme.primary,
    icon: Icons.favorite_rounded,
  ),
  BreathProtocol(
    id: 'triangle',
    name: 'Triangle (3-3-3)',
    tagline: 'Başlangıç · hızlı reset',
    description:
        '3-3-3 basit üçgen ritim. Yeni başlayanlar için ideal giriş; 60 saniyede stres düşürür.',
    inhaleSec: 3,
    holdInSec: 3,
    exhaleSec: 3,
    holdOutSec: 0,
    defaultCycles: 10,
    accent: GlassTheme.educationColor,
    icon: Icons.change_history_rounded,
  ),
  BreathProtocol(
    id: 'extended',
    name: 'Extended Exhale (4-8)',
    tagline: 'Stres atımı',
    description:
        'Uzun nefes verme vagus sinirini aktive eder. 4 al, 8 ver — panik anında hızlı kurtarma protokolü.',
    inhaleSec: 4,
    holdInSec: 0,
    exhaleSec: 8,
    holdOutSec: 0,
    defaultCycles: 8,
    accent: GlassTheme.secondary,
    icon: Icons.air_rounded,
  ),
  BreathProtocol(
    id: 'wim-hof',
    name: 'Wim Hof',
    tagline: 'Enerji · soğuk direnci',
    description:
        'Hızlı derin nefes + uzun tutma. İltihap seviyesini düşürdüğü, metabolizmayı hızlandırdığı gösterildi. '
        'Tanıtım amaçlı 30 tur · 2 dk tutma için güvenli bir ortamda uygula.',
    inhaleSec: 2,
    holdInSec: 0,
    exhaleSec: 2,
    holdOutSec: 0,
    defaultCycles: 30,
    accent: GlassTheme.primary,
    icon: Icons.bolt_rounded,
  ),
];

// ══════════════════════════════════════════════════════════════════════════
// Screen — protocol picker + active session
// ══════════════════════════════════════════════════════════════════════════

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen> {
  BreathProtocol? _active;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GlassTheme.bgPrimary,
      body: DecoratedBox(
        decoration: GlassTheme.backgroundGradient,
        child: SafeArea(
          child: _active == null
              ? _ProtocolPicker(onSelect: (p) => setState(() => _active = p))
              : _BreathSession(
                  protocol: _active!,
                  onExit: () => setState(() => _active = null),
                ),
        ),
      ),
    );
  }
}

// ── Picker ──────────────────────────────────────────────────────────────

class _ProtocolPicker extends StatelessWidget {
  final ValueChanged<BreathProtocol> onSelect;

  const _ProtocolPicker({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          pinned: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded,
                color: GlassTheme.textPrimary),
            tooltip: 'Geri',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: const Text('Nefes', style: GlassTheme.headingMedium),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          sliver: SliverList.list(
            children: [
              Text(
                'Protokol seç',
                style: GlassTheme.manrope(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: GlassTheme.textPrimary,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                '6 bilimsel protokol. Herbiri belirli bir sinir sistemi durumunu hedefler.',
                style: GlassTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              for (final p in _protocols) ...[
                _ProtocolCard(protocol: p, onTap: () => onSelect(p)),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ProtocolCard extends StatelessWidget {
  final BreathProtocol protocol;
  final VoidCallback onTap;

  const _ProtocolCard({required this.protocol, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: protocol.accent.withValues(alpha: 0.15),
              border: Border.all(
                color: protocol.accent.withValues(alpha: 0.4),
              ),
            ),
            child: Icon(protocol.icon, color: protocol.accent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      protocol.name,
                      style: GlassTheme.headingSmall,
                    ),
                    const SizedBox(width: 8),
                    _PatternPill(
                        pattern: protocol.pattern, color: protocol.accent),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  protocol.tagline,
                  style: GlassTheme.bodySmall
                      .copyWith(color: protocol.accent),
                ),
                const SizedBox(height: 8),
                Text(
                  protocol.description,
                  style: GlassTheme.bodySmall,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: GlassTheme.textTertiary),
        ],
      ),
    );
  }
}

class _PatternPill extends StatelessWidget {
  final String pattern;
  final Color color;
  const _PatternPill({required this.pattern, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        pattern,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: color,
        ),
      ),
    );
  }
}

// ── Session ─────────────────────────────────────────────────────────────

class _BreathSession extends StatefulWidget {
  final BreathProtocol protocol;
  final VoidCallback onExit;

  const _BreathSession({required this.protocol, required this.onExit});

  @override
  State<_BreathSession> createState() => _BreathSessionState();
}

class _BreathSessionState extends State<_BreathSession>
    with TickerProviderStateMixin {
  late AnimationController _phaseCtrl;
  Timer? _ticker;
  BreathPhase _phase = BreathPhase.inhale;
  int _phaseRemaining = 0;
  int _cyclesRemaining = 0;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _cyclesRemaining = widget.protocol.defaultCycles;
    _phaseCtrl = AnimationController(vsync: this, duration: Duration(seconds: widget.protocol.inhaleSec));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _phaseCtrl.dispose();
    super.dispose();
  }

  int _durationFor(BreathPhase phase) {
    switch (phase) {
      case BreathPhase.inhale:
        return widget.protocol.inhaleSec;
      case BreathPhase.holdIn:
        return widget.protocol.holdInSec;
      case BreathPhase.exhale:
        return widget.protocol.exhaleSec;
      case BreathPhase.holdOut:
        return widget.protocol.holdOutSec;
    }
  }

  BreathPhase _nextPhase(BreathPhase current) {
    const order = [
      BreathPhase.inhale,
      BreathPhase.holdIn,
      BreathPhase.exhale,
      BreathPhase.holdOut,
    ];
    final idx = order.indexOf(current);
    for (var i = 1; i <= order.length; i++) {
      final next = order[(idx + i) % order.length];
      if (_durationFor(next) > 0) return next;
    }
    return current;
  }

  void _startPhase(BreathPhase phase) {
    final seconds = _durationFor(phase);
    _phaseCtrl.duration = Duration(seconds: seconds);
    setState(() {
      _phase = phase;
      _phaseRemaining = seconds;
    });
    HapticFeedback.lightImpact();
    if (phase == BreathPhase.inhale || phase == BreathPhase.exhale) {
      _phaseCtrl.forward(from: 0);
    } else {
      _phaseCtrl.stop();
    }
  }

  void _toggle() {
    if (_running) {
      _ticker?.cancel();
      _phaseCtrl.stop();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _startPhase(_phase);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _phaseRemaining--);
      if (_phaseRemaining <= 0) {
        final next = _nextPhase(_phase);
        if (next == BreathPhase.inhale) {
          _cyclesRemaining--;
          if (_cyclesRemaining <= 0) {
            _ticker?.cancel();
            _phaseCtrl.stop();
            HapticFeedback.heavyImpact();
            setState(() => _running = false);
            _showCompleteSheet();
            return;
          }
        }
        _startPhase(next);
      }
    });
  }

  void _reset() {
    _ticker?.cancel();
    _phaseCtrl.stop();
    setState(() {
      _running = false;
      _phase = BreathPhase.inhale;
      _cyclesRemaining = widget.protocol.defaultCycles;
      _phaseRemaining = widget.protocol.inhaleSec;
    });
  }

  void _showCompleteSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
        decoration: BoxDecoration(
          color: GlassTheme.bgSecondary,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(GlassTheme.radiusXl),
          ),
          border: Border.all(color: GlassTheme.cardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_rounded,
                color: widget.protocol.accent, size: 56),
            const SizedBox(height: 12),
            const Text('Oturum tamamlandı',
                style: GlassTheme.headingMedium),
            const SizedBox(height: 6),
            Text(
              '${widget.protocol.name} · ${widget.protocol.defaultCycles} tur',
              style: GlassTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            GlassButton(
              label: 'Tekrar yap',
              variant: GlassButtonVariant.primary,
              accentColor: widget.protocol.accent,
              expand: true,
              onPressed: () {
                Navigator.of(ctx).pop();
                _reset();
              },
            ),
            const SizedBox(height: 10),
            GlassButton(
              label: 'Bitir',
              expand: true,
              onPressed: () {
                Navigator.of(ctx).pop();
                widget.onExit();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final proto = widget.protocol;
    final totalSec = _durationFor(_phase);
    // Scale for circle: inhale grows, exhale shrinks, holds stay.
    double targetScale;
    switch (_phase) {
      case BreathPhase.inhale:
        targetScale = 1.0;
        break;
      case BreathPhase.exhale:
        targetScale = 0.0;
        break;
      case BreathPhase.holdIn:
        targetScale = 1.0;
        break;
      case BreathPhase.holdOut:
        targetScale = 0.0;
        break;
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded,
                    color: GlassTheme.textPrimary),
                tooltip: 'Çıkış',
                onPressed: widget.onExit,
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(proto.name, style: GlassTheme.headingSmall),
                    Text(
                      'Tur ${proto.defaultCycles - _cyclesRemaining + 1} / ${proto.defaultCycles}',
                      style: GlassTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded,
                    color: GlassTheme.textPrimary),
                tooltip: 'Sıfırla',
                onPressed: _reset,
              ),
            ],
          ),
        ),
        const Spacer(),
        AnimatedBuilder(
          animation: _phaseCtrl,
          builder: (ctx, _) {
            final t = _phase == BreathPhase.inhale
                ? _phaseCtrl.value
                : _phase == BreathPhase.exhale
                    ? 1 - _phaseCtrl.value
                    : targetScale;
            return _BreathCircle(
              progress: t.clamp(0.0, 1.0).toDouble(),
              color: proto.accent,
              label: _phase.label,
              secondsLeft: _phaseRemaining,
              totalSeconds: totalSec,
            );
          },
        ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Row(
            children: [
              Expanded(
                child: GlassButton(
                  label: _running ? 'Duraklat' : 'Başla',
                  icon: _running
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  variant: GlassButtonVariant.primary,
                  accentColor: proto.accent,
                  size: GlassButtonSize.large,
                  expand: true,
                  onPressed: _toggle,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BreathCircle extends StatelessWidget {
  final double progress; // 0..1 — fullness of breath
  final Color color;
  final String label;
  final int secondsLeft;
  final int totalSeconds;

  const _BreathCircle({
    required this.progress,
    required this.color,
    required this.label,
    required this.secondsLeft,
    required this.totalSeconds,
  });

  @override
  Widget build(BuildContext context) {
    const minRadius = 90.0;
    const maxRadius = 160.0;
    final radius = minRadius + (maxRadius - minRadius) * progress;

    return SizedBox(
      width: maxRadius * 2 + 20,
      height: maxRadius * 2 + 20,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // outer guide ring
          Container(
            width: maxRadius * 2,
            height: maxRadius * 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: GlassTheme.cardBorder,
                width: 1,
              ),
            ),
          ),
          // pulsing glow
          Container(
            width: radius * 2,
            height: radius * 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: 0.35),
                  color.withValues(alpha: 0.04),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.25),
                  blurRadius: 60,
                  spreadRadius: 10,
                ),
              ],
            ),
          ),
          // inner solid disc
          Container(
            width: math.max(radius - 20, 60),
            height: math.max(radius - 20, 60),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.18),
              border: Border.all(color: color, width: 1.5),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label.toUpperCase(),
                style: GlassTheme.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: color,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$secondsLeft',
                style: GlassTheme.manrope(
                  fontSize: 56,
                  fontWeight: FontWeight.w800,
                  color: GlassTheme.textPrimary,
                  letterSpacing: -2,
                  height: 1,
                ),
              ),
              Text(
                '/$totalSeconds sn',
                style: GlassTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
