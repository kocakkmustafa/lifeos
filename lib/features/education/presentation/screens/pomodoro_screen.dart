import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// `/education/pomodoro` — Claude Design V2.
///
/// 1:1 port of `Education Sub-Screens.html` → screen-pomodoro. 240px
/// ring (CustomPaint), serif 48px mono timer "17:24", italic task,
/// 4-dot session tracker (2 done · 1 active · 1 pending), 3 control
/// chips (Duraklat / Mola / Sıfırla), today's sessions timeline.
class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

enum PomodoroMode { focus, shortBreak, longBreak }

class _PomodoroScreenState extends State<PomodoroScreen> {
  static const _focusDurSec = 25 * 60;
  static const _shortBreakSec = 5 * 60;
  static const _longBreakSec = 15 * 60;

  PomodoroMode _mode = PomodoroMode.focus;
  int _secondsLeft = _focusDurSec;
  Timer? _timer;
  bool _running = true;
  int _completedSessions = 2;
  static const _totalSessions = 4;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_running) return;
      setState(() {
        _secondsLeft--;
        if (_secondsLeft <= 0) {
          _next();
        }
      });
    });
  }

  void _next() {
    if (_mode == PomodoroMode.focus) {
      _completedSessions++;
      if (_completedSessions % 4 == 0) {
        _mode = PomodoroMode.longBreak;
        _secondsLeft = _longBreakSec;
      } else {
        _mode = PomodoroMode.shortBreak;
        _secondsLeft = _shortBreakSec;
      }
    } else {
      _mode = PomodoroMode.focus;
      _secondsLeft = _focusDurSec;
    }
  }

  String _format(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dur = _mode == PomodoroMode.focus
        ? _focusDurSec
        : _mode == PomodoroMode.shortBreak
            ? _shortBreakSec
            : _longBreakSec;
    final progress = 1.0 - (_secondsLeft / dur);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.educationPomodoroAppBar,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            AppLocalizations.of(context)!.educationPomodoroSessionHeadline(_completedSessions + 1, _secondsLeft ~/ 60),
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: LifeTokens.accent, width: 2),
              ),
            ),
            child: Text(
              '"Sabah 9–11 odağında zirvende — DDIA okumayı bu pencerede tut, akşama akademik PDF kalmasın."',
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
                  CustomPaint(
                    size: const Size(240, 240),
                    painter: _PomRingPainter(progress: progress),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _mode == PomodoroMode.focus
                            ? AppLocalizations.of(context)!.educationPomodoroFocusMode
                            : _mode == PomodoroMode.shortBreak
                                ? AppLocalizations.of(context)!.educationPomodoroShortBreak
                                : AppLocalizations.of(context)!.educationPomodoroLongBreak,
                        style: LifeType.sectionLabel(context).copyWith(
                          fontSize: 11,
                          letterSpacing: 0.12 * 11,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _format(_secondsLeft),
                        style: LifeType.numLarge(context).copyWith(
                          fontSize: 48,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '"DDIA · caching strategies"',
                        style: LifeType.aiVoice(context).copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _totalSessions; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _completedSessions
                          ? LifeTokens.inkPrimary
                          : (i == _completedSessions
                              ? LifeTokens.accent
                              : LifeTokens.bgInset),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => setState(() => _running = !_running),
                  style: FilledButton.styleFrom(
                    backgroundColor: LifeTokens.accent,
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(44),
                  ),
                  child: Text(_running ? AppLocalizations.of(context)!.educationPomodoroPause : AppLocalizations.of(context)!.educationPomodoroResume),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    _mode = PomodoroMode.shortBreak;
                    _secondsLeft = _shortBreakSec;
                  }),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: LifeTokens.line),
                    foregroundColor: LifeTokens.inkPrimary,
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(44),
                  ),
                  child: Text(AppLocalizations.of(context)!.educationPomodoroBreak),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    _mode = PomodoroMode.focus;
                    _secondsLeft = _focusDurSec;
                    _completedSessions = 0;
                  }),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: LifeTokens.line),
                    foregroundColor: LifeTokens.inkPrimary,
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(44),
                  ),
                  child: Text(AppLocalizations.of(context)!.educationPomodoroReset),
                ),
              ),
            ],
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.educationPomodoroTodaySessions, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          for (final s in const [
            ('07:30 — 07:55', 'DDIA · partitioning', 'odak skoru 9/10 · 0 kesinti',
                '25 dk', 'tamam', false),
            ('08:05 — 08:30', 'DDIA · transactions',
                'odak skoru 8/10 · 1 kısa ara', '25 dk', 'tamam', false),
            ('08:55 — şimdi', 'DDIA · caching', '17:24 kaldı · canlı', '25 dk',
                'aktif', true),
            ('— planlı', 'Anki · system-design 32 kart', 'bir sonraki seans',
                '25 dk', 'bekliyor', false),
          ])
            _sessionRow(context, s),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.only(top: 14),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: LifeTokens.line)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppLocalizations.of(context)!.educationPomodoroTodayTotalFocus,
                    style: LifeType.body(context).copyWith(
                      fontSize: 13,
                      color: LifeTokens.inkSecondary,
                    )),
                Text('2sa 18dk',
                    style: LifeType.numInline(context).copyWith(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sessionRow(
    BuildContext context,
    (String, String, String, String, String, bool) s,
  ) {
    final (t, name, meta, dur, status, active) = s;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: active ? LifeTokens.accent.withValues(alpha: 0.04) : null,
        border: const Border(top: BorderSide(color: LifeTokens.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(t,
                style: LifeType.numCaption(context).copyWith(
                  fontSize: 11,
                  color: LifeTokens.inkTertiary,
                )),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: LifeType.h2(context).copyWith(
                      fontSize: 14,
                      color: active ? LifeTokens.accent : LifeTokens.inkPrimary,
                    )),
                const SizedBox(height: 2),
                Text(meta,
                    style: LifeType.caption(context).copyWith(fontSize: 11)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(dur,
                  style: LifeType.numInline(context).copyWith(
                    fontSize: 13,
                    color: active ? LifeTokens.accent : LifeTokens.inkPrimary,
                  )),
              const SizedBox(height: 2),
              Text(status,
                  style: LifeType.sectionLabel(context).copyWith(fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PomRingPainter extends CustomPainter {
  final double progress;
  _PomRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 12;
    final track = Paint()
      ..color = LifeTokens.bgInset
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius, track);
    final fill = Paint()
      ..color = LifeTokens.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      fill,
    );
  }

  @override
  bool shouldRepaint(covariant _PomRingPainter old) =>
      old.progress != progress;
}
