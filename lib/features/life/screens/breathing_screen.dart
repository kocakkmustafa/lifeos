import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/breathing` — Claude Design V2.
///
/// 1:1 port of `Life Sub-Screens.html` → screen-breathing. 240px ring
/// timer (CustomPaint), 4-bar phase counter mono `4`, ritm caption
/// `4·4·4·4 · döngü 3/6`, 4-pattern grid (Box / Sakin / Denge / Uzun).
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
    final p = _patterns[_patternIndex];
    final phaseLabel = switch (_phase) {
      0 => l10n.lifeBreathingPhaseInhale,
      1 => l10n.lifeBreathingPhaseHold,
      2 => l10n.lifeBreathingPhaseExhale,
      _ => l10n.lifeBreathingPhaseHold,
    };
    final ritmStr = p.seconds
        .where((s) => s > 0)
        .map((s) => s.toString())
        .join(' · ');

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.lifeTopBarBreathing,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            AppLocalizations.of(context)!.lifeBreathingTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: LifePalette.of(context).accent,
                  width: 2,
                ),
              ),
            ),
            child: Text(
              '"Akşam stresin bugün yüksek. Box breathing 90 saniyede sakinleştirir."',
              style: LifeType.aiVoice(context).copyWith(fontSize: 16),
            ),
          ),
          const SizedBox(height: 28),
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
                        palette: LifePalette.of(context),
                        progress:
                            1.0 -
                            (_phaseSecondsLeft /
                                math.max(1, p.seconds[_phase])),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        phaseLabel,
                        style: LifeType.sectionLabel(
                          context,
                        ).copyWith(fontSize: 11, letterSpacing: 0.12 * 11),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$_phaseSecondsLeft',
                        style: LifeType.numLarge(
                          context,
                        ).copyWith(fontSize: 56, height: 1),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppLocalizations.of(context)!.lifeBreathingRhythmCycle(
                          ritmStr,
                          _cycle,
                          _totalCycles,
                        ),
                        style: LifeType.numCaption(context).copyWith(
                          fontSize: 12,
                          color: LifePalette.of(context).inkTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.lifeBreathingRhythm, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            childAspectRatio: 1.4,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            children: [
              for (var i = 0; i < _patterns.length; i++)
                GestureDetector(
                  onTap: () => _selectPattern(i),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _patternIndex == i
                          ? LifePalette.of(context).inkPrimary
                          : Colors.transparent,
                      border: Border.all(
                        color: _patternIndex == i
                            ? LifePalette.of(context).inkPrimary
                            : LifePalette.of(context).line,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _patterns[i].label,
                          style: LifeType.numCaption(context).copyWith(
                            fontSize: 12,
                            color: _patternIndex == i
                                ? LifePalette.of(context).bgPrimary
                                : LifePalette.of(context).inkSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          switch (i) {
                            0 => l10n.lifeBreathingPatternBox,
                            1 => l10n.lifeBreathingPatternCalm,
                            2 => l10n.lifeBreathingPatternBalance,
                            _ => l10n.lifeBreathingPatternLong,
                          },
                          style: LifeType.aiVoice(context).copyWith(
                            fontSize: 11,
                            color: _patternIndex == i
                                ? LifePalette.of(
                                    context,
                                  ).bgPrimary.withValues(alpha: 0.65)
                                : LifePalette.of(context).inkTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: LifeTokens.space5),
          FilledButton(
            onPressed: () => setState(() => _running = !_running),
            style: FilledButton.styleFrom(
              backgroundColor: LifePalette.of(context).accent,
              foregroundColor: LifePalette.of(context).bgPrimary,
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
            child: Text(
              _running ? l10n.lifeBreathingPause : l10n.lifeBreathingResume,
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              AppLocalizations.of(
                context,
              )!.lifeBreathingCyclesHeartbeat(_cycle, _totalCycles),
              style: LifeType.numCaption(context).copyWith(
                fontSize: 11,
                color: LifePalette.of(context).inkTertiary,
              ),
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
      ..color = palette.bgInset
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius, track);

    final fill = Paint()
      ..color = palette.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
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
