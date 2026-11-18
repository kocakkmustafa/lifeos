// LIFE-UI-06 — E4 Haftalık plan (Gümüş Erik). Salt okur: plan düzenleme
// sohbete alınmadı (sohbet yalnız çalışma kaydı yazar); bu yüzden bağlantı
// "Sohbette sor" der ve bir şey vaat etmez.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/life_strings_egitim_b.dart';
import 'package:lifeos/shared/design/tokens.dart';

class WeeklyPlanningScreen extends ConsumerWidget {
  const WeeklyPlanningScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final coursesState = ref.watch(coursesListProvider);
    final planState = ref.watch(weeklyStudyPlanProvider);
    final ready =
        !coursesState.isLoading &&
        !coursesState.hasError &&
        coursesState.hasValue &&
        !planState.isLoading &&
        !planState.hasError &&
        planState.hasValue;
    final failed = coursesState.hasError || planState.hasError;

    final children = <Widget>[];
    if (!ready) {
      if (failed) {
        children.addAll([
          Text(s.eduLoadError, style: LifeType.body(context)),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: LifeChip(
              label: s.eduRetry,
              onTap: () {
                if (ref.read(coursesListProvider).hasError) {
                  ref.invalidate(coursesListProvider);
                }
                if (ref.read(weeklyStudyPlanProvider).hasError) {
                  ref.invalidate(weeklyStudyPlanProvider);
                }
              },
            ),
          ),
        ]);
      } else {
        children.add(const Center(child: CircularProgressIndicator()));
      }
    } else {
      children.addAll(
        _content(context, s, coursesState.requireValue, planState.requireValue),
      );
    }
    children.addAll([
      const SizedBox(height: LifeTokens.space4),
      LifeChatLink(label: s.chatAsk),
    ]);

    return LifeScreenScaffold(
      title: s.eduPlanTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: children,
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    LifeStrings s,
    List<CourseData> courses,
    Map<String, int> plan,
  ) {
    final rows = [
      for (final c in courses)
        if ((plan[c.id] ?? 0) > 0) (name: c.name, minutes: plan[c.id]!),
    ];
    if (rows.isEmpty) {
      return [
        LifeCard(
          child: SizedBox(
            width: double.infinity,
            child: Text(s.eduPlanEmpty, style: LifeType.body(context)),
          ),
        ),
      ];
    }
    final total = rows.fold<int>(0, (a, r) => a + r.minutes);
    final large = MediaQuery.textScalerOf(context).scale(15) / 15 > 1.4;
    return [
      LifeHeroCard(
        label: s.eduPlanHeroLabel,
        value: s.eduDuration(total),
        caption: s.eduPlanCourseCount(rows.length),
      ),
      const SizedBox(height: LifeTokens.space4),
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Semantics(
          header: true,
          child: Text(
            LifeType.upperOf(context, s.eduPlanCoursesLabel),
            style: LifeType.label(context),
          ),
        ),
      ),
      LifeCard(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++)
              LifeRow(
                title: rows[i].name,
                subtitle: large ? s.eduDuration(rows[i].minutes) : null,
                value: large ? null : s.eduDuration(rows[i].minutes),
                divider: i < rows.length - 1,
              ),
          ],
        ),
      ),
    ];
  }
}
