import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/programs/widgets/program_weekly_letter.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Bundle loaded per program-detail visit. Includes the program
/// definition, every day, and the user's active enrollment if any.
class _ProgramDetailBundle {
  final Program program;
  final List<ProgramDay> days;
  final ProgramEnrollment? enrollment;
  const _ProgramDetailBundle({
    required this.program,
    required this.days,
    this.enrollment,
  });
}

final _programDetailProvider = FutureProvider.autoDispose
    .family<_ProgramDetailBundle, String>((ref, id) async {
      final repo = ref.watch(programsRepositoryProvider);
      final program = await repo.programById(id);
      if (program == null) {
        throw StateError('Program not found: $id');
      }
      final days = await repo.daysFor(id);
      // Use allEnrollments so paused enrollments still surface on the detail.
      final enrollments = await repo.allEnrollments();
      ProgramEnrollment? mine;
      for (final e in enrollments) {
        if (e.programId != id || e.status == 'abandoned') continue;
        mine ??= e;
        // SQLite createdAt ties can put completed history before the fresh run.
        if (e.status == 'active') {
          mine = e;
          break;
        }
        if (e.status == 'paused' && mine.status != 'paused') mine = e;
      }
      return _ProgramDetailBundle(
        program: program,
        days: days,
        enrollment: mine,
      );
    });

/// `/programs/:id` — Per-program detail.
///
/// Shows:
///   - Program header (name, description, duration / source pills)
///   - Bugünkü step focus card (large CTA "Bugünü tamamla")
///   - Day timeline (every day with a check / today-ring / faded marker)
///   - Footer "Programı bırak" when enrolled (confirm + abandon)
class ProgramDetailScreen extends ConsumerWidget {
  final String programId;

  const ProgramDetailScreen({super.key, required this.programId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(_programDetailProvider(programId));

    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: l10n.miscProgramDetailTopBarLabel),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              l10n.miscLoadFailed(e),
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).danger),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (bundle) {
          final p = bundle.program;
          final days = bundle.days;
          final enr = bundle.enrollment;
          final currentDay = enr?.currentDayFor(p.durationDays);
          final completedDays = enr?.completedDays ?? const <int>{};
          final isEnrolled = enr != null;
          final isPaused = enr?.status == 'paused';
          final isFinished = completedDays.length >= p.durationDays;

          ProgramDay? todayStepLookup;
          if (currentDay != null) {
            for (final d in days) {
              if (d.dayNumber == currentDay) {
                todayStepLookup = d;
                break;
              }
            }
          }
          // Effectively-final kopya: null-promotion closure içine taşınsın
          // (analyzer sürümleri arasında tutarlı davranış için).
          final todayStep = todayStepLookup;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              // Header
              Text(p.name, style: LifeType.h1(context).copyWith(fontSize: 26)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _Pill(
                    label: AppLocalizations.of(
                      context,
                    )!.programsDurationDays(p.durationDays),
                    icon: Icons.event_repeat,
                    color: LifePalette.of(context).accent,
                  ),
                  if (p.source != null)
                    _Pill(
                      label: p.source!,
                      icon: Icons.bookmark_outline,
                      color: LifePalette.of(context).inkSecondary,
                    ),
                  if (isEnrolled)
                    _Pill(
                      label: l10n.miscProgramDayProgressPill(
                        currentDay!,
                        completedDays.length,
                        p.durationDays,
                      ),
                      icon: Icons.local_fire_department,
                      color: LifePalette.of(context).accent,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(p.description, style: LifeType.body(context)),

              const SizedBox(height: LifeTokens.space6),

              // Paused banner — visible when enrollment is paused.
              // Replaces the today card with a resume CTA.
              if (isPaused) ...[
                _PausedBanner(
                  programName: p.name,
                  onResume: () async {
                    await ref
                        .read(programsRepositoryProvider)
                        .resumeEnrollment(enr!.id);
                    // ignore: unused_result
                    ref.refresh(_programDetailProvider(programId));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text(l10n.miscProgramResumedSnack(p.name)),
                      ),
                    );
                  },
                ),
                const SizedBox(height: LifeTokens.space5),
              ],

              // Weekly letter — Fabulous-letters-inspired milestone note
              // every 7 days. Shows above today's focus card.
              if (isEnrolled &&
                  !isPaused &&
                  !isFinished &&
                  ProgramWeeklyLetter.shouldShow(
                    currentDay: currentDay ?? 0,
                    durationDays: p.durationDays,
                  )) ...[
                ProgramWeeklyLetter(
                  program: p,
                  enrollment: enr,
                  currentDay: currentDay!,
                ),
                const SizedBox(height: LifeTokens.space5),
              ],

              // Today's focus card (only when enrolled, active, not finished)
              if (isEnrolled &&
                  !isPaused &&
                  !isFinished &&
                  todayStep != null) ...[
                _TodayFocusCard(
                  step: todayStep,
                  alreadyCompleted: completedDays.contains(todayStep.dayNumber),
                  onComplete: () async {
                    final programsRepo = ref.read(programsRepositoryProvider);
                    final routinesRepo = ref.read(routineRepositoryProvider);
                    await programsRepo.markDayCompleted(
                      enr.id,
                      todayStep.dayNumber,
                    );
                    // Faz 2.2 evolver — auto-create any routines the
                    // program day suggests. Best-effort: silent skip
                    // on missing templates / DB errors.
                    final newRoutineCount = await programsRepo
                        .activateSuggestedTemplates(
                          programId: p.id,
                          dayNumber: todayStep.dayNumber,
                          routineRepository: routinesRepo,
                        );
                    // ignore: unused_result
                    ref.refresh(_programDetailProvider(programId));
                    if (!context.mounted) return;
                    final message = newRoutineCount > 0
                        ? l10n.miscProgramDayDoneWithRoutines(
                            todayStep.dayNumber,
                            newRoutineCount,
                          )
                        : l10n.miscProgramDayDone(todayStep.dayNumber);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text(message),
                      ),
                    );
                  },
                ),
                const SizedBox(height: LifeTokens.space6),
              ],

              // Finished celebration + graduation CTAs
              if (isFinished) ...[
                _FinishedCard(
                  programName: p.name,
                  durationDays: p.durationDays,
                  completedDaysCount: completedDays.length,
                  onCreateRoutine: () => context.push('/routines/new'),
                  onRestart: () async {
                    await ref.read(programsRepositoryProvider).restart(p.id);
                    // ignore: unused_result
                    ref.refresh(_programDetailProvider(programId));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text(l10n.miscProgramRestartedSnack(p.name)),
                      ),
                    );
                  },
                ),
                const SizedBox(height: LifeTokens.space6),
              ],

              // Enroll CTA (when not yet enrolled)
              if (!isEnrolled) ...[
                ElevatedButton.icon(
                  onPressed: () async {
                    await ref.read(programsRepositoryProvider).enroll(p.id);
                    // ignore: unused_result
                    ref.refresh(_programDetailProvider(programId));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text(
                          l10n.miscProgramStartedSnackDetail(p.name),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow, size: 22),
                  label: Text(
                    l10n.miscProgramStartButton,
                    style: LifeType.body(context).copyWith(
                      color: LifePalette.of(context).bgPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LifePalette.of(context).accent,
                    foregroundColor: LifePalette.of(context).bgPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                ),
                const SizedBox(height: LifeTokens.space6),
              ],

              // Day timeline
              Text(
                l10n.miscProgramSectionDays,
                style: LifeType.sectionLabel(context),
              ),
              const SizedBox(height: 8),
              ...days.map(
                (d) => _DayRow(
                  day: d,
                  isToday: d.dayNumber == currentDay,
                  isCompleted: completedDays.contains(d.dayNumber),
                  isFuture: currentDay != null && d.dayNumber > currentDay,
                  onTap: () => _showDayDetail(context, d),
                ),
              ),

              // Pause CTA (active + not finished)
              if (isEnrolled && !isPaused && !isFinished) ...[
                const SizedBox(height: LifeTokens.space6),
                TextButton.icon(
                  onPressed: () async {
                    await ref
                        .read(programsRepositoryProvider)
                        .pauseEnrollment(enr.id);
                    // ignore: unused_result
                    ref.refresh(_programDetailProvider(programId));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text(l10n.miscProgramPausedSnack(p.name)),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.pause_circle_outline,
                    size: 18,
                    color: LifePalette.of(context).inkSecondary,
                  ),
                  label: Text(
                    l10n.miscProgramPauseButton,
                    style: LifeType.body(
                      context,
                    ).copyWith(color: LifePalette.of(context).inkSecondary),
                  ),
                ),
              ],

              // Abandon footer (enrolled + not finished, regardless of pause)
              if (isEnrolled && !isFinished) ...[
                TextButton.icon(
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(l10n.miscProgramAbandonTitle),
                        content: Text(l10n.miscProgramAbandonBody(p.name)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text(l10n.miscCancel),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            style: FilledButton.styleFrom(
                              backgroundColor: LifePalette.of(context).danger,
                            ),
                            child: Text(l10n.miscProgramAbandonConfirm),
                          ),
                        ],
                      ),
                    );
                    if (confirmed != true) return;
                    await ref
                        .read(programsRepositoryProvider)
                        .abandonEnrollment(enr.id);
                    // ignore: unused_result
                    ref.refresh(_programDetailProvider(programId));
                    if (!context.mounted) return;
                    context.pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text(l10n.miscProgramStoppedSnack(p.name)),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.stop_circle_outlined,
                    size: 18,
                    color: LifePalette.of(
                      context,
                    ).danger.withValues(alpha: 0.85),
                  ),
                  label: Text(
                    l10n.miscProgramAbandonFooter,
                    style: LifeType.body(context).copyWith(
                      color: LifePalette.of(
                        context,
                      ).danger.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _showDayDetail(BuildContext context, ProgramDay d) {
    showModalBottomSheet(
      context: context,
      backgroundColor: LifePalette.of(context).bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: LifePalette.of(
                    context,
                  ).inkSecondary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              AppLocalizations.of(ctx)!.miscProgramDayLabel(d.dayNumber),
              style: LifeType.caption(
                ctx,
              ).copyWith(fontWeight: FontWeight.w700, fontSize: 11),
            ),
            const SizedBox(height: 4),
            Text(d.title, style: LifeType.h1(ctx).copyWith(fontSize: 20)),
            const SizedBox(height: 10),
            Text(d.instruction, style: LifeType.body(ctx)),
          ],
        ),
      ),
    );
  }
}

class _PausedBanner extends StatelessWidget {
  final String programName;
  final Future<void> Function() onResume;
  const _PausedBanner({required this.programName, required this.onResume});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifePalette.of(context).inkSecondary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: LifePalette.of(context).inkSecondary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.pause_circle_outline,
                color: LifePalette.of(context).inkSecondary,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.miscProgramPausedBadge,
                style: LifeType.caption(context).copyWith(
                  color: LifePalette.of(context).inkSecondary,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            AppLocalizations.of(
              context,
            )!.miscProgramPausedBannerBody(programName),
            style: LifeType.body(context),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onResume,
              icon: const Icon(Icons.play_arrow, size: 20),
              label: Text(
                AppLocalizations.of(context)!.miscProgramResumeButton,
                style: LifeType.body(context).copyWith(
                  color: LifePalette.of(context).bgPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: LifePalette.of(context).accent,
                foregroundColor: LifePalette.of(context).bgPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _Pill({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: LifeType.caption(
              context,
            ).copyWith(color: color, fontWeight: FontWeight.w600, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _TodayFocusCard extends StatelessWidget {
  final ProgramDay step;
  final bool alreadyCompleted;
  final Future<void> Function() onComplete;

  const _TodayFocusCard({
    required this.step,
    required this.alreadyCompleted,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: LifePalette.of(context).accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: LifePalette.of(context).accent.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.today,
                color: LifePalette.of(context).accent,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                AppLocalizations.of(
                  context,
                )!.miscProgramTodayDayBadge(step.dayNumber),
                style: LifeType.caption(context).copyWith(
                  color: LifePalette.of(context).accent,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(step.title, style: LifeType.h1(context).copyWith(fontSize: 22)),
          const SizedBox(height: 8),
          Text(step.instruction, style: LifeType.body(context)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: alreadyCompleted ? null : onComplete,
              icon: Icon(
                alreadyCompleted ? Icons.check : Icons.check_circle_outline,
                size: 20,
              ),
              label: Text(
                alreadyCompleted
                    ? AppLocalizations.of(context)!.miscProgramTodayDone
                    : AppLocalizations.of(context)!.miscProgramCompleteToday,
                style: LifeType.body(context).copyWith(
                  color: LifePalette.of(context).bgPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: alreadyCompleted
                    ? LifePalette.of(context).success
                    : LifePalette.of(context).accent,
                foregroundColor: LifePalette.of(context).bgPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FinishedCard extends StatelessWidget {
  final String programName;
  final int durationDays;
  final int completedDaysCount;
  final VoidCallback onCreateRoutine;
  final Future<void> Function() onRestart;

  const _FinishedCard({
    required this.programName,
    required this.durationDays,
    required this.completedDaysCount,
    required this.onCreateRoutine,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    final missedDays = durationDays - completedDaysCount;
    final consistencyPct = ((completedDaysCount / durationDays) * 100).round();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: LifePalette.of(context).success.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: LifePalette.of(context).success.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.celebration,
                color: LifePalette.of(context).success,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.miscProgramFinishedBadge,
                style: LifeType.caption(context).copyWith(
                  color: LifePalette.of(context).success,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            AppLocalizations.of(
              context,
            )!.miscProgramDaysCompleted(durationDays),
            style: LifeType.h1(context).copyWith(fontSize: 22),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context)!.programsGraduationSummary(
              programName,
              completedDaysCount,
              durationDays,
              consistencyPct,
              missedDays > 0
                  ? AppLocalizations.of(
                      context,
                    )!.programsGraduationMissedSuffix(missedDays)
                  : '',
            ),
            style: LifeType.body(context),
          ),
          const SizedBox(height: 14),

          // Primary CTA — go to Smart Builder to make this permanent
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onCreateRoutine,
              icon: const Icon(Icons.add_task, size: 20),
              label: Text(
                AppLocalizations.of(context)!.miscProgramCreateOwnRoutine,
                style: LifeType.body(context).copyWith(
                  color: LifePalette.of(context).bgPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: LifePalette.of(context).success,
                foregroundColor: LifePalette.of(context).bgPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Secondary — restart the same program
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onRestart,
              icon: Icon(
                Icons.replay,
                size: 18,
                color: LifePalette.of(context).success,
              ),
              label: Text(
                AppLocalizations.of(context)!.miscProgramRestartButton,
                style: LifeType.body(context).copyWith(
                  color: LifePalette.of(context).success,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: LifePalette.of(context).success.withValues(alpha: 0.5),
                ),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  final ProgramDay day;
  final bool isToday;
  final bool isCompleted;
  final bool isFuture;
  final VoidCallback onTap;

  const _DayRow({
    required this.day,
    required this.isToday,
    required this.isCompleted,
    required this.isFuture,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final markerBg = isCompleted
        ? LifePalette.of(context).accent
        : (isToday
              ? LifePalette.of(context).accent.withValues(alpha: 0.18)
              : LifePalette.of(context).accentSoft.withValues(alpha: 0.35));
    final markerBorder = isToday
        ? LifePalette.of(context).accent
        : (isCompleted ? LifePalette.of(context).accent : Colors.transparent);
    final markerIcon = isCompleted ? Icons.check : null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: markerBg,
                shape: BoxShape.circle,
                border: Border.all(color: markerBorder, width: 2),
              ),
              alignment: Alignment.center,
              child: markerIcon != null
                  ? Icon(
                      markerIcon,
                      size: 16,
                      color: LifePalette.of(context).bgPrimary,
                    )
                  : Text(
                      '${day.dayNumber}',
                      style: LifeType.caption(context).copyWith(
                        fontWeight: FontWeight.w700,
                        color: isFuture
                            ? LifePalette.of(context).inkSecondary
                            : LifePalette.of(context).inkPrimary,
                        fontSize: 12,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                day.title,
                style: LifeType.body(context).copyWith(
                  fontSize: 15,
                  color: isFuture
                      ? LifePalette.of(
                          context,
                        ).inkSecondary.withValues(alpha: 0.85)
                      : LifePalette.of(context).inkPrimary,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 16,
              color: LifePalette.of(
                context,
              ).inkSecondary.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}
