import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// `/education/pomodoro` — Claude Design V2.
///
/// 1:1 port of `Education Sub-Screens.html` → screen-pomodoro. 240px
/// ring (CustomPaint), serif 48px mono timer "17:24", italic task,
/// 4-dot session tracker (2 done · 1 active · 1 pending), 3 control
/// chips (Duraklat / Mola / Sıfırla), today's sessions timeline.
///
/// v2 L-028c/L-030 — oturumlar eskiden YALNIZ widget state'indeydi: ekrandan
/// çıkınca uçuyordu ve hiçbir yere çalışma süresi yazılmıyordu (paywall'lı
/// `/education/analytics` bu yüzden yapısal olarak asla dolamıyordu). Artık
/// tamamlanan her odak bloğu seçilen konuya `StudyDailyLogs`'a yazılır ve
/// "bugünkü oturumlar" listesi kalıcı kayıtlardan okunur.
class PomodoroScreen extends ConsumerStatefulWidget {
  const PomodoroScreen({super.key});

  @override
  ConsumerState<PomodoroScreen> createState() => _PomodoroScreenState();
}

enum PomodoroMode { focus, shortBreak, longBreak }

class _PomodoroScreenState extends ConsumerState<PomodoroScreen> {
  static const _focusDurSec = 25 * 60;
  static const _shortBreakSec = 5 * 60;
  static const _longBreakSec = 15 * 60;

  PomodoroMode _mode = PomodoroMode.focus;
  int _secondsLeft = _focusDurSec;
  Timer? _timer;

  /// v2 denetim bulgusu — DURAKLATILMIŞ başlar. Eskiden ekran açılır açılmaz
  /// sayaç koşuyordu; oturumlar yalnız bellekteyken bu zararsızdı, ama
  /// kalıcı yazıma bağladıktan sonra ekranı açıp bırakan kullanıcıya 25
  /// dakikalık HAYALET çalışma logu yazıyordu (ısı haritasını, seriyi ve
  /// paralı analitiği şişirirdi) — "uydurma veri yok" ilkesinin ihlali.
  bool _running = false;
  int _completedSessions = 0;
  static const _totalSessions = 4;

  /// Çalışma süresinin yazılacağı konu. `StudyDailyLogs.courseId` gerçek bir
  /// FK — konusuz kayıt YAZILAMAZ. Konu seçili değilken biten blok kalıcı
  /// olmaz ve kullanıcıya bu açıkça söylenir (sessiz kayıp yok).
  String? _courseId;

  /// Bu koşumda konu seçili olmadığı için kalıcı yazılamayan blok sayısı.
  int _unsavedBlocks = 0;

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
      // Gerçekten biten odak bloğu → KALICI yazım (L-028c): ekrandan çıkınca
      // uçmasın, analitik dolsun. Ekrandaki liste kalıcı kayıtları okur, bu
      // yüzden ayrıca bir "bu koşumun oturumları" state'i TUTULMAZ.
      _persistBlock(_focusDurSec ~/ 60);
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

  /// Tamamlanan odak bloğunu kalıcı çalışma logu olarak yazar. Konu seçili
  /// değilse YAZMAZ ve sayacı artırır — ekran bunu kullanıcıya söyler.
  Future<void> _persistBlock(int minutes) async {
    final courseId = _courseId;
    if (courseId == null) {
      setState(() => _unsavedBlocks++);
      return;
    }
    final container = ProviderScope.containerOf(context, listen: false);
    final bool ok;
    try {
      ok = await ref
          .read(studyLogServiceProvider)
          .logStudy(minutes: minutes, courseId: courseId);
    } catch (_) {
      if (mounted) setState(() => _unsavedBlocks++);
      return;
    }
    if (ok) {
      container.invalidate(todayStudyLogsProvider);
      container.invalidate(studyHeatmapProvider);
      // v2 kapı-3: kayıt sonrası eğitim analitiği (30 günlük istatistik) tazelenir (denetim 2026-07-29)
      container.invalidate(educationRangeStatsProvider);
      container.invalidate(weeklyReviewStatsProvider);
    } else if (mounted) {
      setState(() => _unsavedBlocks++);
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

  Widget _timerDisplay(BuildContext context, double progress) {
    final l10n = AppLocalizations.of(context)!;
    final modeText = _mode == PomodoroMode.focus
        ? l10n.educationPomodoroFocusMode
        : _mode == PomodoroMode.shortBreak
        ? l10n.educationPomodoroShortBreak
        : l10n.educationPomodoroLongBreak;
    final clockText = _format(_secondsLeft);
    final contextText = _mode == PomodoroMode.focus
        ? l10n.educationPomodoroFocusLabel
        : l10n.educationPomodoroBreakLabel;
    final modeStyle = LifeType.sectionLabel(
      context,
    ).copyWith(fontSize: 11, letterSpacing: 0.12 * 11);
    final clockStyle = LifeType.numLarge(
      context,
    ).copyWith(fontSize: 48, height: 1);
    final contextStyle = LifeType.aiVoice(context).copyWith(fontSize: 12);

    Widget content({TextAlign? align}) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(modeText, style: modeStyle, textAlign: align),
        const SizedBox(height: 8),
        Text(clockText, style: clockStyle, textAlign: align),
        const SizedBox(height: 8),
        Text(contextText, style: contextStyle, textAlign: align),
      ],
    );

    Widget decoration() => ExcludeSemantics(
      child: IgnorePointer(
        child: CustomPaint(
          key: const ValueKey('pomodoro-ring-decoration'),
          size: const Size(240, 240),
          painter: _PomRingPainter(
            palette: LifePalette.of(context),
            progress: progress,
          ),
        ),
      ),
    );

    final defaults = DefaultTextStyle.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final textDirection = Directionality.of(context);
    final locale = Localizations.maybeLocaleOf(context);
    final heightBehavior =
        defaults.textHeightBehavior ??
        DefaultTextHeightBehavior.maybeOf(context);

    ({double height, bool withinWidth, int lines}) measure(
      String text,
      TextStyle style,
    ) {
      var effective = style.inherit ? defaults.style.merge(style) : style;
      if (MediaQuery.boldTextOf(context)) {
        effective = effective.merge(
          const TextStyle(fontWeight: FontWeight.bold),
        );
      }
      final painter = TextPainter(
        text: TextSpan(text: text, style: effective),
        textAlign: defaults.textAlign ?? TextAlign.start,
        textDirection: textDirection,
        textScaler: textScaler,
        locale: locale,
        textWidthBasis: defaults.textWidthBasis,
        textHeightBehavior: heightBehavior,
      )..layout(maxWidth: 240);
      try {
        final lines = painter.computeLineMetrics();
        return (
          height: painter.height,
          withinWidth: lines.every((line) => line.width <= 240),
          lines: lines.length,
        );
      } finally {
        painter.dispose();
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final hasSpacingOverride =
            MediaQuery.maybeLineHeightScaleFactorOverrideOf(context) != null ||
            MediaQuery.maybeLetterSpacingOverrideOf(context) != null ||
            MediaQuery.maybeWordSpacingOverrideOf(context) != null;
        var compact = false;
        if (constraints.maxWidth >= 240 && !hasSpacingOverride) {
          final mode = measure(modeText, modeStyle);
          final clock = measure(clockText, clockStyle);
          final contextMetrics = measure(contextText, contextStyle);
          compact =
              mode.withinWidth &&
              clock.withinWidth &&
              contextMetrics.withinWidth &&
              clock.lines == 1 &&
              mode.height + clock.height + contextMetrics.height + 16 <= 240;
        }
        if (compact) {
          return Center(
            child: SizedBox(
              key: const ValueKey('pomodoro-ring-compact'),
              width: 240,
              height: 240,
              child: Stack(
                alignment: Alignment.center,
                children: [decoration(), content()],
              ),
            ),
          );
        }
        return Column(
          key: const ValueKey('pomodoro-ring-expanded'),
          mainAxisSize: MainAxisSize.min,
          children: [
            content(align: TextAlign.center),
            const SizedBox(height: 20),
            Center(child: decoration()),
          ],
        );
      },
    );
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
            AppLocalizations.of(context)!.educationPomodoroSessionHeadline(
              _completedSessions + 1,
              _secondsLeft ~/ 60,
            ),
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
              AppLocalizations.of(context)!.educationPomodoroFocusTip,
              style: LifeType.aiVoice(context).copyWith(fontSize: 16),
            ),
          ),
          const SizedBox(height: 20),
          _courseSelector(context),
          const SizedBox(height: 20),
          _timerDisplay(context, progress),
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
                          ? LifePalette.of(context).inkPrimary
                          : (i == _completedSessions
                                ? LifePalette.of(context).accent
                                : LifePalette.of(context).bgInset),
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
                    backgroundColor: LifePalette.of(context).accent,
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(44),
                  ),
                  child: Text(
                    _running
                        ? AppLocalizations.of(context)!.educationPomodoroPause
                        : AppLocalizations.of(context)!.educationPomodoroResume,
                  ),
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
                    side: BorderSide(color: LifePalette.of(context).line),
                    foregroundColor: LifePalette.of(context).inkPrimary,
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(44),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.educationPomodoroBreak,
                  ),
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
                    side: BorderSide(color: LifePalette.of(context).line),
                    foregroundColor: LifePalette.of(context).inkPrimary,
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(44),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.educationPomodoroReset,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(
            AppLocalizations.of(context)!.educationPomodoroTodaySessions,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          if (_unsavedBlocks > 0) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LifePalette.of(context).bgInset,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: LifePalette.of(context).warning),
              ),
              child: Text(
                AppLocalizations.of(
                  context,
                )!.educationPomodoroUnsavedBlocks(_unsavedBlocks),
                style: LifeType.caption(context),
              ),
            ),
            const SizedBox(height: LifeTokens.space2),
          ],
          // v2 L-028c — liste artık KALICI kayıtlardan gelir; ekrandan çıkıp
          // dönünce de durur (eskiden yalnız widget state'indeydi).
          _todaySessions(context),
        ],
      ),
    );
  }

  /// Bugün KALICI yazılmış çalışma logları (konu + dakika) + gün toplamı.
  Widget _todaySessions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final logsAsync = ref.watch(todayStudyLogsProvider);
    final coursesAsync = ref.watch(coursesListProvider);
    if (logsAsync.isLoading) return _readLoading(60);
    if (logsAsync.hasError) {
      return _readError(context, () => ref.invalidate(todayStudyLogsProvider));
    }
    final logs = logsAsync.requireValue;
    if (logs.isEmpty) {
      return EmptyState(
        icon: Icons.timer_outlined,
        message: l10n.educationPomodoroSessionsEmpty,
      );
    }
    if (coursesAsync.isLoading) return _readLoading(60);
    if (coursesAsync.hasError) {
      return _readError(context, () => ref.invalidate(coursesListProvider));
    }
    final courses = coursesAsync.requireValue;
    final nameById = {for (final c in courses) c.id: c.name};
    final total = logs.fold<int>(0, (sum, log) => sum + log.minutesStudied);
    return Column(
      children: [
        for (final log in logs)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: LifePalette.of(context).line),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    nameById[log.courseId] ?? log.courseId,
                    style: LifeType.h2(context).copyWith(fontSize: 14),
                  ),
                ),
                Text(
                  l10n.educationPomodoroDurationMinutes(log.minutesStudied),
                  style: LifeType.numInline(context).copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.only(top: 14),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: LifePalette.of(context).line),
            ),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              Text(
                l10n.educationPomodoroTodayTotalFocus,
                style: LifeType.body(context).copyWith(
                  fontSize: 13,
                  color: LifePalette.of(context).inkSecondary,
                ),
              ),
              Text(
                _durationLabel(context, total),
                style: LifeType.numInline(context).copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _readLoading(double height) => SizedBox(
    height: height,
    child: const Center(child: CircularProgressIndicator()),
  );

  Widget _readError(BuildContext context, VoidCallback onRetry) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.genericError, style: LifeType.body(context)),
        const SizedBox(height: 8),
        LifeButton.ghost(label: l10n.retry, onPressed: onRetry),
      ],
    );
  }

  String _durationLabel(BuildContext context, int totalMinutes) {
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    final l10n = AppLocalizations.of(context)!;
    return h > 0
        ? l10n.educationPomodoroDurationHoursMinutes(h, m)
        : l10n.educationPomodoroDurationMinutes(m);
  }

  /// Konu seçici — çalışma süresinin hangi konuya yazılacağını belirler.
  /// Hiç konu yoksa dürüst yönlendirme gösterir (sessizce kaybetmek yerine).
  Widget _courseSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final coursesAsync = ref.watch(coursesListProvider);

    return coursesAsync.when(
      skipLoadingOnRefresh: false,
      skipLoadingOnReload: false,
      skipError: false,
      loading: () => _readLoading(48),
      error: (_, _) =>
          _readError(context, () => ref.invalidate(coursesListProvider)),
      data: (courses) {
        if (courses.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: LifePalette.of(context).bgInset,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: LifePalette.of(context).warning),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.educationPomodoroNoCourses,
                  style: LifeType.body(context).copyWith(fontSize: 13),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => context.push('/education/courses/new'),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: LifePalette.of(context).line),
                    foregroundColor: LifePalette.of(context).inkPrimary,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(l10n.educationPomodoroAddCourse),
                ),
              ],
            ),
          );
        }
        // Seçim yoksa ilk konuyu ön-seç: kullanıcı bir şey yapmadan da
        // süresi kaydedilsin (konuyu istediğinde değiştirir).
        _courseId ??= courses.first.id;
        final selectedCourseId = courses.any((course) => course.id == _courseId)
            ? _courseId
            : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.educationPomodoroCourseLabel,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: selectedCourseId,
              isExpanded: true,
              decoration: InputDecoration(
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: LifePalette.of(context).line),
                ),
                hintText: l10n.educationPomodoroCoursePick,
              ),
              items: [
                for (final c in courses)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _courseId = v),
            ),
          ],
        );
      },
    );
  }
}

class _PomRingPainter extends CustomPainter {
  final double progress;
  _PomRingPainter({required this.progress, required this.palette});
  final LifePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 12;
    final track = Paint()
      ..color = palette.bgInset
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius, track);
    final fill = Paint()
      ..color = palette.accent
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
      old.progress != progress || old.palette != palette;
}
