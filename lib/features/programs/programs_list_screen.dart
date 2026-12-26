import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/features/programs/widgets/program_parts.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_program.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/life_format.dart';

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

/// `/programs` — Gümüş Erik (tuval E7). Sürdürdüklerin + Keşfet.
///
/// Salt okur görünüm; başlatma yerel yürütme eylemidir. Sohbet program
/// yazmadığı için yalnız "Sohbette sor" bağlantısı vardır.
class ProgramsListScreen extends ConsumerWidget {
  const ProgramsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final async = ref.watch(_programsBundleProvider);

    return LifeScreenScaffold(
      title: s.programsTitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              s.programLoadFailed,
              style: LifeType.body(context).copyWith(color: p.danger),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (bundle) {
          final activeIds = bundle.enrollments.map((e) => e.programId).toSet();
          final byId = {for (final pr in bundle.programs) pr.id: pr};
          final discover = bundle.programs
              .where((pr) => !activeIds.contains(pr.id))
              .toList();
          return RefreshIndicator(
            onRefresh: () => ref.refresh(_programsBundleProvider.future),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                if (bundle.programs.isEmpty) ...[
                  LifeCard(
                    title: s.programNoneTitle,
                    child: Text(
                      s.programNoneNote,
                      style: LifeType.caption(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (bundle.enrollments.isNotEmpty) ...[
                  _SectionLabel(s.programActiveSection),
                  for (final enr in bundle.enrollments)
                    if (byId[enr.programId] case final pr?) ...[
                      _ActiveCard(
                        program: pr,
                        enrollment: enr,
                        onTap: () => context.push('/programs/${pr.id}'),
                      ),
                      const SizedBox(height: 12),
                    ],
                ],
                if (discover.isNotEmpty) ...[
                  _SectionLabel(s.programLibrarySection),
                  LifeCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < discover.length; i++)
                          LifeRow(
                            title: discover[i].name,
                            subtitle: s.programDuration(
                              discover[i].durationDays,
                            ),
                            divider: i < discover.length - 1,
                            onTap: () =>
                                context.push('/programs/${discover[i].id}'),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                LifeChatLink(label: s.chatAsk),
                const SizedBox(height: 8),
                Text(s.programChatNote, style: LifeType.caption(context)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
    child: Semantics(
      header: true,
      child: Text(
        LifeType.upperOf(context, text),
        style: LifeType.label(context),
      ),
    ),
  );
}

class _ActiveCard extends StatelessWidget {
  final Program program;
  final ProgramEnrollment enrollment;
  final VoidCallback onTap;
  const _ActiveCard({
    required this.program,
    required this.enrollment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final total = program.durationDays;
    final done = enrollment.completedDays.length;
    final day = total > 0 ? enrollment.currentDayFor(total) : 0;
    final frac = programFraction(done, total);
    final pct = programPercent(done, total);
    final paused = enrollment.status == 'paused';
    return Semantics(
      container: true,
      label:
          '${program.name}, ${s.programDoneOf(done, total)}, ${lifePercent(pct)}',
      child: LifeCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(program.name, style: LifeType.cardTitle(context)),
                ),
                const SizedBox(width: 8),
                Text(
                  lifePercent(pct),
                  style: LifeType.numInline(
                    context,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                s.programDayOf(day, total),
                s.programDoneOf(done, total),
                if (paused) s.programPausedTag,
              ].join(' · '),
              style: LifeType.caption(context),
            ),
            const SizedBox(height: 12),
            LifeBar(value: frac),
          ],
        ),
      ),
    );
  }
}
