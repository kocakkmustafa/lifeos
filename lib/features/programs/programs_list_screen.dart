import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Seeds the sample programs on first read, then returns the list +
/// active enrollments tuple. Cached via FutureProvider.
final _programsBundleProvider =
    FutureProvider<
      ({List<Program> programs, List<ProgramEnrollment> enrollments})
    >((ref) async {
      final repo = ref.watch(programsRepositoryProvider);
      await repo.seedDefaultsIfEmpty();
      final programs = await repo.listAllPrograms();
      final enrollments = await repo.activeEnrollments();
      return (programs: programs, enrollments: enrollments);
    });

/// `/programs` — Fabulous Journeys-style multi-day program library.
///
/// Faz 2 scaffold. Shows: active enrollments (current day + completion
/// progress) on top, then every available program with an "Başla"
/// button. Tap → enrolls and refreshes.
class ProgramsListScreen extends ConsumerWidget {
  const ProgramsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(_programsBundleProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: l10n.miscProgramsTopBarLabel),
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
          final activeIds = bundle.enrollments.map((e) => e.programId).toSet();
          return RefreshIndicator(
            onRefresh: () => ref.refresh(_programsBundleProvider.future),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                // Hero
                Text(
                  l10n.miscProgramsTopBarLabel,
                  style: LifeType.h1(context).copyWith(fontSize: 26),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.miscProgramsHeroSubtitle,
                  style: LifeType.caption(context),
                ),
                const SizedBox(height: LifeTokens.space5),

                // Active enrollments block
                if (bundle.enrollments.isNotEmpty) ...[
                  Text(
                    l10n.miscSectionActive,
                    style: LifeType.sectionLabel(context),
                  ),
                  const SizedBox(height: 8),
                  ...bundle.enrollments.map((enr) {
                    final p = bundle.programs.firstWhere(
                      (p) => p.id == enr.programId,
                      orElse: () => Program(
                        id: '',
                        name: l10n.miscProgramUnknown,
                        description: '',
                        durationDays: 0,
                      ),
                    );
                    final currentDay = enr.currentDayFor(p.durationDays);
                    final progress =
                        enr.completedDays.length /
                        (p.durationDays == 0 ? 1 : p.durationDays);
                    return InkWell(
                      onTap: p.id.isEmpty
                          ? null
                          : () => context.push('/programs/${p.id}'),
                      borderRadius: BorderRadius.circular(12),
                      child: _ActiveEnrollmentCard(
                        program: p,
                        currentDay: currentDay,
                        progress: progress.clamp(0.0, 1.0),
                      ),
                    );
                  }),
                  const SizedBox(height: LifeTokens.space6),
                ],

                // Available programs
                Text(
                  l10n.miscProgramsSectionLibrary,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 8),
                ...bundle.programs.map(
                  (p) => InkWell(
                    onTap: () => context.push('/programs/${p.id}'),
                    borderRadius: BorderRadius.circular(12),
                    child: _ProgramCard(
                      program: p,
                      enrolled: activeIds.contains(p.id),
                      onEnroll: () async {
                        await ref.read(programsRepositoryProvider).enroll(p.id);
                        // ignore: unused_result
                        ref.refresh(_programsBundleProvider);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            behavior: SnackBarBehavior.floating,
                            content: Text(l10n.miscProgramStartedSnack(p.name)),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ActiveEnrollmentCard extends StatelessWidget {
  final Program program;
  final int currentDay;
  final double progress;

  const _ActiveEnrollmentCard({
    required this.program,
    required this.currentDay,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifePalette.of(context).accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: LifePalette.of(context).accent.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  program.name,
                  style: LifeType.body(
                    context,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: LifePalette.of(context).accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  AppLocalizations.of(
                    context,
                  )!.miscProgramDayCounter(currentDay, program.durationDays),
                  style: LifeType.caption(context).copyWith(
                    color: LifePalette.of(context).bgPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: LifePalette.of(
              context,
            ).accentSoft.withValues(alpha: 0.45),
            valueColor: AlwaysStoppedAnimation(LifePalette.of(context).accent),
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
          ),
        ],
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  final Program program;
  final bool enrolled;
  final Future<void> Function() onEnroll;

  const _ProgramCard({
    required this.program,
    required this.enrolled,
    required this.onEnroll,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifePalette.of(context).accentSoft.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: LifePalette.of(context).accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  AppLocalizations.of(
                    context,
                  )!.miscProgramDurationDays(program.durationDays),
                  style: LifeType.caption(context).copyWith(
                    color: LifePalette.of(context).accent,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
              const Spacer(),
              if (program.source != null)
                Text(
                  program.source!,
                  style: LifeType.caption(context).copyWith(fontSize: 11),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            program.name,
            style: LifeType.body(
              context,
            ).copyWith(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(program.description, style: LifeType.caption(context)),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: enrolled ? null : onEnroll,
              style: ElevatedButton.styleFrom(
                backgroundColor: enrolled
                    ? LifePalette.of(context).accentSoft
                    : LifePalette.of(context).accent,
                foregroundColor: LifePalette.of(context).bgPrimary,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: Text(
                enrolled
                    ? AppLocalizations.of(context)!.miscProgramCtaActive
                    : AppLocalizations.of(context)!.miscProgramStart,
                style: LifeType.body(context).copyWith(
                  color: enrolled
                      ? LifePalette.of(context).inkSecondary
                      : LifePalette.of(context).bgPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
