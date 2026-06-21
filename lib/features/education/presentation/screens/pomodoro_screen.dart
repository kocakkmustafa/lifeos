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
  int _completedSessions = 0;
  static const _totalSessions = 4;

  // Real focus sessions completed during this live run. Starts empty —
  // no fabricated history. Each entry records the wall-clock window and
  // the focus duration of a session the user actually finished here.
  final List<_PomSession> _sessions = [];
  DateTime _currentSessionStart = DateTime.now();

  @override
  void initState() {
    super.initState();
    _currentSessionStart = DateTime.now();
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
      // A real focus block just finished — record it honestly.
      _sessions.add(_PomSession(
        start: _currentSessionStart,
        end: DateTime.now(),
        focusSeconds: _focusDurSec,
      ));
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
      _currentSessionStart = DateTime.now();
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
              AppLocalizations.of(context)!.educationPomodoroFocusTip,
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
                        _mode == PomodoroMode.focus
                            ? AppLocalizations.of(context)!
                                .educationPomodoroFocusLabel
                            : AppLocalizations.of(context)!
                                .educationPomodoroBreakLabel,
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
                    _sessions.clear();
                    _currentSessionStart = DateTime.now();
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
          if (_sessions.isEmpty)
            EmptyState(
              icon: Icons.timer_outlined,
              message:
                  AppLocalizations.of(context)!.educationPomodoroSessionsEmpty,
            )
          else ...[
            for (final s in _sessions) _sessionRow(context, s),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.only(top: 14),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: LifeTokens.line)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                      AppLocalizations.of(context)!
                          .educationPomodoroTodayTotalFocus,
                      style: LifeType.body(context).copyWith(
                        fontSize: 13,
                        color: LifeTokens.inkSecondary,
                      )),
                  Text(_totalFocusLabel(context),
                      style:
                          LifeType.numInline(context).copyWith(fontSize: 14)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Localized "Xsa Ydk" / "X h Y min" summary of all real sessions today.
  String _totalFocusLabel(BuildContext context) {
    final totalMinutes =
        _sessions.fold<int>(0, (sum, s) => sum + s.focusSeconds) ~/ 60;
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    final l10n = AppLocalizations.of(context)!;
    return h > 0
        ? l10n.educationPomodoroDurationHoursMinutes(h, m)
        : l10n.educationPomodoroDurationMinutes(m);
  }

  Widget _sessionRow(BuildContext context, _PomSession s) {
    final t = '${_clock(s.start)} — ${_clock(s.end)}';
    final dur = AppLocalizations.of(context)!
        .educationPomodoroDurationMinutes(s.focusSeconds ~/ 60);
    final status = AppLocalizations.of(context)!.educationPomodoroStatusDone;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: LifeTokens.line)),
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
            child: Text(
                AppLocalizations.of(context)!.educationPomodoroFocusLabel,
                style: LifeType.h2(context).copyWith(
                  fontSize: 14,
                  color: LifeTokens.inkPrimary,
                )),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(dur,
                  style: LifeType.numInline(context).copyWith(
                    fontSize: 13,
                    color: LifeTokens.inkPrimary,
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

  String _clock(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

/// A focus block the user actually completed during this live run.
class _PomSession {
  final DateTime start;
  final DateTime end;
  final int focusSeconds;
  const _PomSession({
    required this.start,
    required this.end,
    required this.focusSeconds,
  });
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
