// LifeOS detail-flow modals — Workout / Transaction / Pomodoro / Mood.
//
// 1:1 ports of `Detail Flows.html` (Delivery 3 / 4 of the Claude design
// handoff). Every flow is a single `showLife*Sheet(context)` function that
// returns a Future<T?>; callers don't need to know which underlying widget
// is mounted. The sheets are bottom-aligned, draggable, and capped at 92%
// of the screen so the user can dismiss with a single swipe.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

// ── Shell helpers ──────────────────────────────────────────────────

/// Sets up the bottom-sheet shell used by every detail flow.
Future<T?> _showLifeSheet<T>(
  BuildContext context, {
  required String title,
  required Widget Function(BuildContext) builder,
  String? closeLabel,
  String? saveLabel,
  VoidCallback? onSave,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: LifeTokens.bgPrimary,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      return FractionallySizedBox(
        heightFactor: 0.92,
        child: Column(
          children: [
            _DragHandle(),
            _SheetHead(
              title: title,
              closeLabel: closeLabel,
              saveLabel: saveLabel,
              onClose: () => Navigator.of(sheetCtx).maybePop(),
              onSave: onSave,
            ),
            Expanded(child: builder(sheetCtx)),
          ],
        ),
      );
    },
  );
}

class _DragHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _SheetHead extends StatelessWidget {
  final String title;
  final String? closeLabel;
  final String? saveLabel;
  final VoidCallback onClose;
  final VoidCallback? onSave;

  const _SheetHead({
    required this.title,
    required this.onClose,
    this.closeLabel,
    this.saveLabel,
    this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: LifeTokens.line)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onClose,
            child: Text(
              closeLabel ?? '✕',
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkTertiary,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                title,
                style: LifeType.h2(context).copyWith(fontSize: 17),
              ),
            ),
          ),
          if (saveLabel != null && onSave != null)
            GestureDetector(
              onTap: onSave,
              child: Text(
                saveLabel!,
                style: LifeType.body(context).copyWith(
                  fontSize: 14,
                  color: LifeTokens.accent,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else
            SizedBox(width: closeLabel != null ? closeLabel!.length * 8 : 14),
        ],
      ),
    );
  }
}

// ── 1 · Workout session sheet ──────────────────────────────────────

Future<void> showLifeWorkoutSheet(BuildContext context) {
  return _showLifeSheet<void>(
    context,
    title: 'Push Day · A',
    saveLabel: 'bitir',
    onSave: () => Navigator.of(context).maybePop(),
    builder: (ctx) => const _WorkoutSheetBody(),
  );
}

class _WorkoutSheetBody extends StatefulWidget {
  const _WorkoutSheetBody();
  @override
  State<_WorkoutSheetBody> createState() => _WorkoutSheetBodyState();
}

class _WorkoutSheetBodyState extends State<_WorkoutSheetBody> {
  // Set rows: (set#, weight, reps, done).
  final List<List<dynamic>> _bench = [
    [1, '80', '6', true],
    [2, '82.5', '5', true],
    [3, '85', '4', false],
  ];
  final List<List<dynamic>> _incline = [
    [1, '', '', false],
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        _hero(context),
        const SizedBox(height: 18),
        _exerciseBlock(
          context,
          name: 'Bench Press',
          meta: '3 set · 4-6 tekrar · 90 sn dinlenme',
          sets: _bench,
        ),
        const SizedBox(height: 14),
        _exerciseBlock(
          context,
          name: 'Incline DB Press',
          meta: '3 set · 8-10 tekrar · 60 sn',
          sets: _incline,
        ),
        const SizedBox(height: LifeTokens.space5),
        Text('DİNLENME ZAMANLAYICI', style: LifeType.sectionLabel(context)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: LifeTokens.bgElevated,
            borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          ),
          child: Column(
            children: [
              Text('0:48', style: LifeType.hero(context).copyWith(fontSize: 36)),
              const SizedBox(height: 4),
              Text("90 SN'LİK DİNLENMENİN 48. SN",
                  style: LifeType.sectionLabel(context)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: LifeButton(
            label: 'Sonraki sete geç',
            onPressed: () {},
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: LifeButton(
            label: 'Antrenmanı sonlandır',
            style: LifeButtonStyle.ghost,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
      ],
    );
  }

  Widget _hero(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [LifeTokens.domainHealth, Color(0xFF4B6B3F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(LifeTokens.radiusSheet),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CANLI · 24 DK GEÇTİ',
              style: LifeType.sectionLabel(context).copyWith(
                color: LifeTokens.bgPrimary.withValues(alpha: 0.7),
              )),
          const SizedBox(height: 6),
          Text(
            'Push Day · A',
            style: LifeType.h1(context).copyWith(
              color: LifeTokens.bgPrimary,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('24:18',
                  style: LifeType.hero(context).copyWith(
                    color: LifeTokens.bgPrimary,
                    fontSize: 36,
                  )),
              const SizedBox(width: 8),
              Text(
                '/ tahmini 52 dk',
                style: LifeType.numCaption(context).copyWith(
                  color: LifeTokens.bgPrimary.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final h in const [0.3, 0.5, 0.75, 0.9, 0.7, 0.6, 0.8, 0.95, 0.88, 0.65, 0.7, 0.78])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: Container(
                      height: 22 * h,
                      decoration: BoxDecoration(
                        color: LifeTokens.bgPrimary.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('kalp · 142 BPM',
                  style: LifeType.numCaption(context).copyWith(
                    fontSize: 11,
                    color: LifeTokens.bgPrimary.withValues(alpha: 0.7),
                  )),
              Text('kalori · 218',
                  style: LifeType.numCaption(context).copyWith(
                    fontSize: 11,
                    color: LifeTokens.bgPrimary.withValues(alpha: 0.7),
                  )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _exerciseBlock(
    BuildContext context, {
    required String name,
    required String meta,
    required List<List<dynamic>> sets,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: LifeType.h2(context).copyWith(fontSize: 16)),
          const SizedBox(height: 2),
          Text(meta,
              style: LifeType.numCaption(context).copyWith(fontSize: 11)),
          const SizedBox(height: 8),
          for (var i = 0; i < sets.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    child: Text('${sets[i][0]}',
                        style: LifeType.numCaption(context).copyWith(fontSize: 12)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Set',
                        style:
                            LifeType.caption(context).copyWith(fontSize: 12)),
                  ),
                  _miniInput(initial: sets[i][1] as String, hint: 'kg'),
                  const SizedBox(width: 6),
                  _miniInput(initial: sets[i][2] as String, hint: 'rep'),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => setState(() {
                      sets[i][3] = !(sets[i][3] as bool);
                    }),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: (sets[i][3] as bool)
                            ? LifeTokens.success
                            : Colors.transparent,
                        border: Border.all(
                          color: (sets[i][3] as bool)
                              ? LifeTokens.success
                              : LifeTokens.line,
                          width: 1.5,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: (sets[i][3] as bool)
                          ? const Icon(Icons.check,
                              size: 14, color: LifeTokens.bgPrimary)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _miniInput({required String initial, required String hint}) {
    final ctrl = TextEditingController(text: initial);
    return SizedBox(
      width: 56,
      child: TextField(
        controller: ctrl,
        textAlign: TextAlign.center,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          isCollapsed: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 6),
          filled: true,
          fillColor: LifeTokens.bgElevated,
          border: OutlineInputBorder(
            borderSide: const BorderSide(color: LifeTokens.line),
            borderRadius: BorderRadius.circular(6),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: LifeTokens.line),
            borderRadius: BorderRadius.circular(6),
          ),
          hintText: hint,
        ),
        style: TextStyle(
          fontFamily: LifeType.numInline(context).fontFamily,
          fontSize: 13,
          color: LifeTokens.inkPrimary,
        ),
      ),
    );
  }
}

// ── 2 · Transaction sheet (modal version of /finance/quick-entry) ──

Future<void> showLifeTransactionSheet(BuildContext context) {
  // Delegate to the existing full-screen quick-entry route. Keeping it as
  // a route rather than a duplicate sheet avoids two divergent copies of
  // the same form.
  context.push('/finance/quick-entry');
  return Future.value();
}

// ── 3 · Pomodoro session sheet ─────────────────────────────────────

Future<void> showLifePomodoroSheet(BuildContext context) {
  return _showLifeSheet<void>(
    context,
    title: 'Pomodoro · session',
    builder: (ctx) => const _PomodoroSheetBody(),
  );
}

class _PomodoroSheetBody extends StatefulWidget {
  const _PomodoroSheetBody();

  @override
  State<_PomodoroSheetBody> createState() => _PomodoroSheetBodyState();
}

class _PomodoroSheetBodyState extends State<_PomodoroSheetBody> {
  Timer? _timer;
  Duration _remaining = const Duration(minutes: 17, seconds: 24);
  int _sessionsDone = 1;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _running = !_running;
    });
    _timer?.cancel();
    if (_running) {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_remaining.inSeconds <= 0) {
          t.cancel();
          setState(() {
            _running = false;
            _sessionsDone = (_sessionsDone + 1).clamp(0, 4);
            _remaining = const Duration(minutes: 25);
          });
        } else {
          setState(() => _remaining -= const Duration(seconds: 1));
        }
      });
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: LifeTokens.bgElevated,
            borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('GÖREV', style: LifeType.sectionLabel(context)),
              const SizedBox(height: 4),
              Text('Matematik · Lineer Cebir',
                  style: LifeType.h2(context).copyWith(fontSize: 16)),
            ],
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
                  painter: _RingPainter(
                    progress: 1 -
                        _remaining.inSeconds /
                            const Duration(minutes: 25).inSeconds,
                    track: LifeTokens.bgInset,
                    fill: LifeTokens.domainEducation,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_fmt(_remaining),
                        style: LifeType.hero(context).copyWith(fontSize: 56)),
                    const SizedBox(height: 8),
                    Text('KALAN', style: LifeType.sectionLabel(context)),
                    const SizedBox(height: 4),
                    Text(
                      'session $_sessionsDone / 4',
                      style:
                          LifeType.numCaption(context).copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(4, (i) {
              final done = i < _sessionsDone;
              final active = i == _sessionsDone && _running;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: done || active
                        ? LifeTokens.domainEducation
                        : LifeTokens.bgInset,
                    shape: BoxShape.circle,
                    border: active
                        ? Border.all(
                            color: LifeTokens.domainEducation
                                .withValues(alpha: 0.4),
                            width: 3,
                          )
                        : null,
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: LifeButton.accent(
            label: _running ? 'Duraklat' : 'Başlat',
            onPressed: _toggle,
            icon: _running ? Icons.pause : Icons.play_arrow,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: LifeButton.ghost(
                label: 'Mola',
                onPressed: () => setState(() {
                  _remaining = const Duration(minutes: 5);
                }),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: LifeButton.ghost(
                label: 'Sıfırla',
                onPressed: () => setState(() {
                  _remaining = const Duration(minutes: 25);
                  _running = false;
                  _timer?.cancel();
                }),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color track;
  final Color fill;
  _RingPainter({required this.progress, required this.track, required this.fill});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - 8) / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = track,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5707963267948966,
      6.283185307179586 * progress.clamp(0.0, 1.0).toDouble(),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 8
        ..color = fill,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.track != track || old.fill != fill;
}

// ── 4 · Mood entry sheet ───────────────────────────────────────────

Future<void> showLifeMoodSheet(BuildContext context) {
  return _showLifeSheet<void>(
    context,
    title: 'Ruh hali',
    saveLabel: 'kaydet',
    onSave: () {
      HapticFeedback.lightImpact();
      Navigator.of(context).maybePop();
    },
    builder: (ctx) => const _MoodSheetBody(),
  );
}

class _MoodSheetBody extends StatefulWidget {
  const _MoodSheetBody();
  @override
  State<_MoodSheetBody> createState() => _MoodSheetBodyState();
}

class _MoodSheetBodyState extends State<_MoodSheetBody> {
  int _mood = 3; // 0..4
  final Set<String> _tags = {'düşünceli'};
  final _ctrl = TextEditingController();

  static const _faces = ['😞', '🙁', '😐', '🙂', '😄'];
  static const _tags_ = [
    'enerjik', 'düşünceli', 'yorgun', 'kaygılı', 'odaklı', 'mutlu',
    'huzurlu', 'motiveli', 'üzgün', 'kızgın', 'sakin', 'minnettar',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Center(
          child: Text(
            'Bugün nasıl hissediyorsun?',
            textAlign: TextAlign.center,
            style: LifeType.h1(context).copyWith(fontSize: 22),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List<Widget>.generate(_faces.length, (i) {
            final active = i == _mood;
            return GestureDetector(
              onTap: () => setState(() => _mood = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: active ? 58 : 50,
                height: active ? 58 : 50,
                decoration: BoxDecoration(
                  color:
                      active ? LifeTokens.domainLife : LifeTokens.bgElevated,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  _faces[i],
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('uzaktım',
                style: LifeType.numCaption(context).copyWith(fontSize: 11)),
            Text('tam hizada',
                style: LifeType.numCaption(context).copyWith(fontSize: 11)),
          ],
        ),
        const SizedBox(height: LifeTokens.space5),
        Text('ETİKETLER', style: LifeType.sectionLabel(context)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final t in _tags_)
              GestureDetector(
                onTap: () => setState(() {
                  _tags.contains(t) ? _tags.remove(t) : _tags.add(t);
                }),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _tags.contains(t)
                        ? LifeTokens.inkPrimary
                        : LifeTokens.bgPrimary,
                    border: Border.all(
                      color: _tags.contains(t)
                          ? LifeTokens.inkPrimary
                          : LifeTokens.line,
                    ),
                    borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
                  ),
                  child: Text(
                    t,
                    style: LifeType.body(context).copyWith(
                      fontSize: 12.5,
                      color: _tags.contains(t)
                          ? LifeTokens.bgPrimary
                          : LifeTokens.inkSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: LifeTokens.space5),
        Text('NEDEN', style: LifeType.sectionLabel(context)),
        const SizedBox(height: 8),
        TextField(
          controller: _ctrl,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Bir cümleyle açıkla — bugün neden böyle hissettin?',
            hintStyle: LifeType.body(context).copyWith(
              fontSize: 14,
              color: LifeTokens.inkTertiary,
            ),
            filled: true,
            fillColor: LifeTokens.bgElevated,
            contentPadding: const EdgeInsets.all(14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
              borderSide: const BorderSide(color: LifeTokens.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
              borderSide: const BorderSide(color: LifeTokens.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
              borderSide:
                  const BorderSide(color: LifeTokens.domainLife, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: LifeTokens.space4),
        const AiCard(
          roleTag: 'GÜNLÜK NOT',
          body:
              '"Son 3 gün aynı etiket geçiyor — bunu bir günlük yazıya çevirsek desen netleşir."',
        ),
      ],
    );
  }
}
