// LIFE-UI-06 — E4 Haftalık değerlendirme (Gümüş Erik).
// Okuduğu veri: weeklyReviewStatsProvider (Drift study_daily_logs + courses +
// study_programs). Çalışma kaydı sohbetten yazılabildiği için bağlantı
// "Sohbette çalışma kaydı ekle" der; plan sohbetten değişmez ve vaat edilmez.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/life_strings_egitim_b.dart';
import 'package:lifeos/shared/design/tokens.dart';

class WeeklyReviewScreen extends ConsumerWidget {
  const WeeklyReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final async = ref.watch(weeklyReviewStatsProvider);
    return LifeScreenScaffold(
      title: s.eduReviewTitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Text(s.eduLoadError, style: LifeType.body(context)),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: LifeChip(
                label: s.eduRetry,
                onTap: () => ref.invalidate(weeklyReviewStatsProvider),
              ),
            ),
          ],
        ),
        data: (m) => _body(context, s, m),
      ),
    );
  }

  Widget _body(BuildContext context, LifeStrings s, WeeklyReviewStats m) {
    final completion = m.completion;
    final pct = eduPercent(completion);
    final done = s.eduDuration(m.totalMinutes);
    final hasData = m.totalMinutes > 0 || m.subjects.isNotEmpty;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        LifeHeroCard(
          label: s.eduReviewHeroLabel,
          value: pct ?? done,
          caption: pct != null
              ? s.eduReviewVsPlan(done, s.eduDuration(m.plannedMinutes))
              : s.eduReviewNoPlan(done),
          progress: (completion != null && completion.isFinite)
              ? completion.clamp(0.0, 1.0)
              : null,
          stats: [
            LifeHeroStat(s.eduReviewStudied, done),
            LifeHeroStat(
              s.eduReviewPlanned,
              m.plannedMinutes > 0 ? s.eduDuration(m.plannedMinutes) : '—',
            ),
          ],
        ),
        const SizedBox(height: LifeTokens.space4),
        if (!hasData)
          LifeCard(
            child: SizedBox(
              width: double.infinity,
              child: Text(s.eduReviewEmpty, style: LifeType.body(context)),
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              header: true,
              child: Text(
                LifeType.upperOf(context, s.eduReviewSubjects),
                style: LifeType.label(context),
              ),
            ),
          ),
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                for (var i = 0; i < m.subjects.length; i++)
                  _SubjectRow(
                    s: s,
                    subject: m.subjects[i],
                    divider: i < m.subjects.length - 1,
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: LifeTokens.space4),
        LifeChatLink(label: s.studyChatAdd),
      ],
    );
  }
}

class _SubjectRow extends StatelessWidget {
  final LifeStrings s;
  final WeeklySubjectProgress subject;
  final bool divider;
  const _SubjectRow({
    required this.s,
    required this.subject,
    required this.divider,
  });

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final ratio = subject.ratio;
    final safe = (ratio != null && ratio.isFinite) ? ratio : null;
    final done = s.eduDuration(subject.actualMinutes);
    final line = safe == null
        ? done
        : s.eduSubjectOf(done, s.eduDuration(subject.plannedMinutes));
    final status = safe == null
        ? null
        : safe >= 1
        ? s.eduSubjectReached
        : safe < .5
        ? s.eduSubjectLow
        : s.eduSubjectOnTrack;
    return Container(
      constraints: const BoxConstraints(minHeight: LifeRow.minHeight),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.eduSessionName(subject.name), style: LifeType.body(context)),
          if (safe != null) ...[
            const SizedBox(height: 8),
            LifeBar(value: safe, semanticLabel: eduPercent(safe)),
          ],
          const SizedBox(height: 6),
          Text(line, style: LifeType.numCaption(context)),
          if (status != null) Text(status, style: LifeType.caption(context)),
        ],
      ),
    );
  }
}
