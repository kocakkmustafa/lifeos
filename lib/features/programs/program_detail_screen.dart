import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/programs/widgets/program_parts.dart';
import 'package:lifeos/features/programs/widgets/program_weekly_letter.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_program.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/life_format.dart';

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

/// `/programs/:id` — Gümüş Erik (tuval E7, Program ayrıntısı).
///
/// Kahraman kart (ilerleme), bugünün adımı, günler listesi (tamam/bekliyor
/// metin etiketiyle). Başlat/duraklat/devam/bırak/bugünü tamamla yerel
/// yürütme eylemleridir. Sohbet program yazmadığı için yalnız "Sohbette sor".
class ProgramDetailScreen extends ConsumerWidget {
  final String programId;

  const ProgramDetailScreen({super.key, required this.programId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final pal = LifePalette.of(context);
    final async = ref.watch(_programDetailProvider(programId));

    return LifeScreenScaffold(
      title: s.programTitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              s.programLoadFailed,
              style: LifeType.body(context).copyWith(color: pal.danger),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (bundle) {
          final p = bundle.program;
          final days = bundle.days;
          final enr = bundle.enrollment;
          final total = p.durationDays;
          final currentDay = enr == null || total <= 0
              ? null
              : enr.currentDayFor(total);
          final completedDays = enr?.completedDays ?? const <int>{};
          final isEnrolled = enr != null;
          final isPaused = enr?.status == 'paused';
          final isFinished = total > 0 && completedDays.length >= total;

          ProgramDay? todayLookup;
          if (currentDay != null) {
            for (final d in days) {
              if (d.dayNumber == currentDay) {
                todayLookup = d;
                break;
              }
            }
          }
          final todayStep = todayLookup;

          Future<void> refreshWith(String message) async {
            // Only the reload is wanted; the watching widget reads the new value.
            // ignore: unused_result
            ref.refresh(_programDetailProvider(programId));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                content: Text(message),
              ),
            );
          }

          final done = completedDays.length;
          final heroLabel = isPaused
              ? s.programPausedTag
              : isFinished
              ? s.programFinishedTag
              : isEnrolled
              ? s.programStartedTag
              : s.programTitle;
          final todayDone =
              todayStep != null && completedDays.contains(todayStep.dayNumber);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              LifeHeroCard(
                label: heroLabel,
                value: isEnrolled
                    ? lifePercent(programPercent(done, total))
                    : s.programDuration(total),
                caption: isEnrolled
                    ? '${p.name} · ${s.programDayOf(currentDay ?? 0, total)}'
                          ' · ${s.programDoneOf(done, total)}'
                    : p.name,
                progress: isEnrolled ? programFraction(done, total) : null,
              ),
              const SizedBox(height: 12),
              LifeCard(
                title: p.name,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.description, style: LifeType.body(context)),
                    if (p.source != null) ...[
                      const SizedBox(height: 8),
                      Text(p.source!, style: LifeType.caption(context)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (isPaused) ...[
                LifeCard(
                  title: s.programPausedTag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.programPausedNote(p.name),
                        style: LifeType.body(context),
                      ),
                      const SizedBox(height: 12),
                      ProgramAction(
                        primary: true,
                        label: s.programResume,
                        onPressed: () async {
                          await ref
                              .read(programsRepositoryProvider)
                              .resumeEnrollment(enr!.id);
                          await refreshWith(s.programResumedSnack(p.name));
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              if (isEnrolled &&
                  !isPaused &&
                  !isFinished &&
                  ProgramWeeklyLetter.shouldShow(
                    currentDay: currentDay ?? 0,
                    durationDays: total,
                  )) ...[
                ProgramWeeklyLetter(
                  program: p,
                  enrollment: enr,
                  currentDay: currentDay!,
                ),
                const SizedBox(height: 12),
              ],

              if (isEnrolled &&
                  !isPaused &&
                  !isFinished &&
                  todayStep != null) ...[
                LifeCard(
                  title:
                      '${s.programTodayLabel} · '
                      '${s.programDayLabel(todayStep.dayNumber)}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(todayStep.title, style: LifeType.h2(context)),
                      const SizedBox(height: 6),
                      Text(
                        todayStep.instruction,
                        style: LifeType.body(context),
                      ),
                      const SizedBox(height: 12),
                      ProgramAction(
                        primary: !todayDone,
                        label: todayDone
                            ? s.programTodayDone
                            : s.programCompleteToday,
                        onPressed: todayDone
                            ? null
                            : () async {
                                final programsRepo = ref.read(
                                  programsRepositoryProvider,
                                );
                                final routinesRepo = ref.read(
                                  routineRepositoryProvider,
                                );
                                await programsRepo.markDayCompleted(
                                  enr.id,
                                  todayStep.dayNumber,
                                );
                                // Best-effort: önerilen şablonlardan rutin
                                // kurar; eksik şablon/DB hatasında sessiz.
                                final n = await programsRepo
                                    .activateSuggestedTemplates(
                                      programId: p.id,
                                      dayNumber: todayStep.dayNumber,
                                      routineRepository: routinesRepo,
                                    );
                                await refreshWith(
                                  n > 0
                                      ? s.programDayDoneRoutinesSnack(
                                          todayStep.dayNumber,
                                          n,
                                        )
                                      : s.programDayDoneSnack(
                                          todayStep.dayNumber,
                                        ),
                                );
                              },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              if (isFinished) ...[
                LifeCard(
                  title: s.programFinishedTag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.programFinishedSummary(
                          done,
                          total,
                          programPercent(done, total),
                          total > done ? total - done : 0,
                        ),
                        style: LifeType.body(context),
                      ),
                      const SizedBox(height: 12),
                      ProgramAction(
                        primary: true,
                        label: s.programRestart,
                        onPressed: () async {
                          await ref
                              .read(programsRepositoryProvider)
                              .restart(p.id);
                          await refreshWith(s.programRestartedSnack(p.name));
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                LifeInsightCard(
                  tag: LifeType.upperOf(context, s.programTitle),
                  text: s.programRoutineAsk,
                ),
                const SizedBox(height: 12),
              ],

              if (!isEnrolled) ...[
                ProgramAction(
                  primary: true,
                  label: s.programStart,
                  onPressed: () async {
                    await ref.read(programsRepositoryProvider).enroll(p.id);
                    await refreshWith(s.programStartedSnack(p.name));
                  },
                ),
                const SizedBox(height: 12),
              ],

              if (days.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                  child: Semantics(
                    header: true,
                    child: Text(
                      LifeType.upperOf(context, s.programDaysSection),
                      style: LifeType.label(context),
                    ),
                  ),
                ),
                LifeCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < days.length; i++)
                        _dayRow(
                          context,
                          s,
                          days[i],
                          isToday: days[i].dayNumber == currentDay,
                          done: completedDays.contains(days[i].dayNumber),
                          enrolled: isEnrolled,
                          divider: i < days.length - 1,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              if (isEnrolled && !isPaused && !isFinished) ...[
                ProgramAction(
                  label: s.programPause,
                  onPressed: () async {
                    await ref
                        .read(programsRepositoryProvider)
                        .pauseEnrollment(enr.id);
                    await refreshWith(s.programPausedSnack(p.name));
                  },
                ),
                const SizedBox(height: 8),
              ],
              if (isEnrolled && !isFinished) ...[
                ProgramAction(
                  danger: true,
                  label: s.programAbandon,
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(s.programAbandonTitle),
                        content: Text(s.programAbandonBody(p.name)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text(s.programCancel),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            style: FilledButton.styleFrom(
                              backgroundColor: pal.danger,
                              foregroundColor: pal.onAccent,
                            ),
                            child: Text(s.programAbandonConfirm),
                          ),
                        ],
                      ),
                    );
                    if (confirmed != true) return;
                    await ref
                        .read(programsRepositoryProvider)
                        .abandonEnrollment(enr.id);
                    // Only the reload is wanted; the watching widget reads it.
                    // ignore: unused_result
                    ref.refresh(_programDetailProvider(programId));
                    if (!context.mounted) return;
                    context.pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text(s.programStoppedSnack(p.name)),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],

              LifeChatLink(label: s.chatAsk),
              const SizedBox(height: 8),
              Text(s.programChatNote, style: LifeType.caption(context)),
            ],
          );
        },
      ),
    );
  }

  Widget _dayRow(
    BuildContext context,
    LifeStrings s,
    ProgramDay d, {
    required bool isToday,
    required bool done,
    required bool enrolled,
    required bool divider,
  }) {
    final p = LifePalette.of(context);
    final status = done
        ? s.programStatusDone
        : isToday
        ? s.programStatusToday
        : enrolled
        ? s.programStatusPending
        : null;
    return LifeRow(
      title: d.title,
      subtitle: s.programDayLabel(d.dayNumber),
      divider: divider,
      onTap: () => _showDayDetail(context, d),
      trailing: status == null
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (done) ...[
                  Icon(Icons.check_rounded, size: 16, color: p.success),
                  const SizedBox(width: 4),
                ],
                Text(
                  status,
                  style: LifeType.caption(context).copyWith(
                    color: done ? p.success : p.inkSecondary,
                    fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
    );
  }

  void _showDayDetail(BuildContext context, ProgramDay d) {
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LifeType.upperOf(ctx, s.programDayLabel(d.dayNumber)),
                style: LifeType.label(ctx),
              ),
              const SizedBox(height: 6),
              Text(d.title, style: LifeType.h2(ctx)),
              const SizedBox(height: 10),
              Text(d.instruction, style: LifeType.body(ctx)),
            ],
          ),
        ),
      ),
    );
  }
}
