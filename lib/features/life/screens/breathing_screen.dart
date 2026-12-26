import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_detay.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/breathing` — Gümüş Erik (tuval Yasam6): halka sayaç, ritim seçici,
/// duraklat düğmesi. Sayaç düğmeleri ekranda kalır.
class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen>
    with SingleTickerProviderStateMixin {
  static const _patterns = <_Pattern>[
    _Pattern('4–4–4–4', [4, 4, 4, 4]),
    _Pattern('4–7–8', [4, 7, 8, 0]),
    _Pattern('5–5', [5, 0, 5, 0]),
    _Pattern('3–6', [3, 0, 6, 0]),
  ];

  int _patternIndex = 0;
  int _phase = 0;
  int _phaseSecondsLeft = 4;
  int _cycle = 1;
  static const _totalCycles = 6;
  Timer? _timer;
  bool _running = true;

  late AnimationController _ringAnim;

  @override
  void initState() {
    super.initState();
    _ringAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_running) return;
      setState(() {
        _phaseSecondsLeft--;
        if (_phaseSecondsLeft <= 0) {
          _advancePhase();
        }
      });
    });
  }

  void _advancePhase() {
    final secs = _patterns[_patternIndex].seconds;
    int next = _phase;
    int tries = 0;
    do {
      next = (next + 1) % 4;
      tries++;
    } while (secs[next] == 0 && tries < 4);
    _phase = next;
    if (_phase == 0) {
      _cycle++;
      if (_cycle > _totalCycles) {
        _running = false;
        _cycle = _totalCycles;
      }
    }
    _phaseSecondsLeft = secs[_phase];
  }

  void _selectPattern(int i) {
    setState(() {
      _patternIndex = i;
      _phase = 0;
      _cycle = 1;
      _phaseSecondsLeft = _patterns[i].seconds[0];
      _running = true;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ringAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final pal = LifePalette.of(context);
    final p = _patterns[_patternIndex];
    final phaseLabel = switch (_phase) {
      0 => l10n.lifeBreathingPhaseInhale,
      1 => l10n.lifeBreathingPhaseHold,
      2 => l10n.lifeBreathingPhaseExhale,
      _ => l10n.lifeBreathingPhaseHold,
    };
    final ritmStr = p.seconds
        .where((v) => v > 0)
        .map((v) => v.toString())
        .join(' · ');
    String patternName(int i) => switch (i) {
      0 => l10n.lifeBreathingPatternBox,
      1 => l10n.lifeBreathingPatternCalm,
      2 => l10n.lifeBreathingPatternBalance,
      _ => l10n.lifeBreathingPatternLong,
    };

    return LifeScreenScaffold(
      title: s.breathingScreenTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.lifeBreathingTitle, style: LifeType.h2(context)),
          const SizedBox(height: 8),
          Text(l10n.lifeBreathingGuidance, style: LifeType.caption(context)),
          const SizedBox(height: LifeTokens.space6),
          Center(
            child: SizedBox(
              width: 240,
              height: 240,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _ringAnim,
                    builder: (_, _) => CustomPaint(
                      size: const Size(240, 240),
                      painter: _BreathRingPainter(
                        palette: pal,
                        progress:
                            1.0 -
                            (_phaseSecondsLeft /
                                math.max(1, p.seconds[_phase])),
                      ),
                    ),
                  ),
                  // Inside a fixed ring: large text scales down to fit it.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          LifeType.upperOf(context, phaseLabel),
                          style: LifeType.label(context),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$_phaseSecondsLeft',
                          style: LifeType.numLarge(
                            context,
                          ).copyWith(fontSize: 56, height: 1),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.lifeBreathingRhythmCycle(
                            ritmStr,
                            _cycle,
                            _totalCycles,
                          ),
                          style: LifeType.numCaption(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(
            LifeType.upperOf(context, l10n.lifeBreathingRhythm),
            style: LifeType.label(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          Row(
            children: [
              for (var i = 0; i < _patterns.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: _patternIndex == i,
                    child: InkWell(
                      onTap: () => _selectPattern(i),
                      borderRadius: BorderRadius.circular(LifeTokens.radiusSm),
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: LifeRow.minHeight,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _patternIndex == i
                              ? pal.accentSoft
                              : pal.glassCard,
                          border: Border.all(
                            color: _patternIndex == i ? pal.accent : pal.line,
                          ),
                          borderRadius: BorderRadius.circular(
                            LifeTokens.radiusSm,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _patterns[i].label,
                              style: LifeType.numCaption(context).copyWith(
                                color: _patternIndex == i
                                    ? pal.accentText
                                    : pal.inkPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              patternName(i),
                              style: LifeType.caption(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: LifeTokens.space5),
          FilledButton(
            onPressed: () => setState(() => _running = !_running),
            style: FilledButton.styleFrom(
              backgroundColor: pal.accent,
              foregroundColor: pal.onAccent,
              minimumSize: const Size.fromHeight(kLifeTouchTarget),
              shape: const StadiumBorder(),
              textStyle: LifeType.body(
                context,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
            child: Text(
              _running ? l10n.lifeBreathingPause : l10n.lifeBreathingResume,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              l10n.lifeBreathingCyclesHeartbeat(_cycle, _totalCycles),
              style: LifeType.numCaption(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pattern {
  final String label;
  final List<int> seconds;
  const _Pattern(this.label, this.seconds);
}

class _BreathRingPainter extends CustomPainter {
  final double progress;
  _BreathRingPainter({required this.progress, required this.palette});
  final LifePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 12;
    final track = Paint()
      ..color = palette.barTrack
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, track);

    final fill = Paint()
      ..color = palette.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    const start = -math.pi / 2;
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      fill,
    );
  }

  @override
  bool shouldRepaint(covariant _BreathRingPainter old) =>
      old.progress != progress || old.palette != palette;
}
