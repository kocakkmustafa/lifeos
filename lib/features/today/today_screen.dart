import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/features/today/widgets/day_summary_card.dart';
import 'package:lifeos/features/today/widgets/sick_day_card.dart';
import 'package:lifeos/features/today/widgets/story_tasks_card.dart';
import 'package:lifeos/features/today/widgets/today_priority_section.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/motion.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/today` — Gümüş Erik Bugün (LIFE-UI-03).
///
/// "Ekranlar gösterir, sohbet yazar": hedef ilerlemeleri, rutinler ve günün
/// görevleri yalnız GÖSTERİLİR. Elle kayıt (su +250, hızlı kayıt çubuğu, ruh
/// hâli, günlük kutusu) ekrandan kalktı; tek giriş yolu logolu
/// "Sohbette ekle" satırıdır (su, kalori ve görev sohbette yazılabilir) (`/chat`). Veri yolları (sağlayıcılar,
/// Drift/Hive, servisler) değişmedi; bu ekran yalnız okur.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key, this.ritualCard});

  /// L2-102: the ritual's card, given by the router (Today does not import
  /// the ritual, which itself reads Today's areas).
  final Widget? ritualCard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(todayDateProvider);
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    return LifeScreenScaffold(
      title: s.today,
      trailing: IconButton(
        tooltip: s.search,
        onPressed: () => context.push('/search'),
        constraints: const BoxConstraints(
          minWidth: kLifeTouchTarget,
          minHeight: kLifeTouchTarget,
        ),
        icon: Icon(Icons.search, size: 22, color: p.inkPrimary),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(
            LifeType.upperOf(context, _dateLabel(context, date)),
            style: LifeType.label(context),
          ),
          const SizedBox(height: 12),
          // L2-102: the morning or evening ritual, only while one is due.
          ?ritualCard,
          LifeEnter(child: _GoalsHero(date: date)),
          const SizedBox(height: 14),
          const LifeEnter(index: 1, child: _RoutinesCard()),
          const SizedBox(height: 14),
          const SickDayCard(),
          const TodayPrioritySection(),
          // L2-081: tasks told in the chat, to do apart from done today.
          StoryTasksCard(date: date),
          const DaySummaryCard(),
          const SizedBox(height: 14),
          LifeChatLink(label: s.chatAdd),
          const SizedBox(height: 12),
          Text(s.notMedical, style: LifeType.caption(context)),
        ],
      ),
    );
  }

  String _dateLabel(BuildContext context, DateTime date) {
    final l10n = AppLocalizations.of(context)!;
    final months = [
      l10n.todayMonthJanuary,
      l10n.todayMonthFebruary,
      l10n.todayMonthMarch,
      l10n.todayMonthApril,
      l10n.todayMonthMay,
      l10n.todayMonthJune,
      l10n.todayMonthJuly,
      l10n.todayMonthAugust,
      l10n.todayMonthSeptember,
      l10n.todayMonthOctober,
      l10n.todayMonthNovember,
      l10n.todayMonthDecember,
    ];
    final weekdays = [
      l10n.todayWeekdayMonday,
      l10n.todayWeekdayTuesday,
      l10n.todayWeekdayWednesday,
      l10n.todayWeekdayThursday,
      l10n.todayWeekdayFriday,
      l10n.todayWeekdaySaturday,
      l10n.todayWeekdaySunday,
    ];
    final month = months[date.month - 1];
    final weekday = weekdays[date.weekday - 1];
    return '${date.day} $month · $weekday';
  }
}

/// Hedef kahramanı: iş tamamlama yüzdesi + su ve alınan kalori çubukları.
/// Gerçek veri kaynakları: eğitim görev özeti, hidrasyon VM'si, sağlık
/// toplamları. Kaynağı olmayan hedef (harcanan kalori) GÖSTERİLMEZ.
class _GoalsHero extends ConsumerWidget {
  const _GoalsHero({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final education = ref.watch(educationSummaryProvider(date));
    final water = ref.watch(hydrationFrontVMProvider(date));
    final health = ref.watch(healthAggregatesProvider(date));

    final hasTasks = education.totalTasks > 0;
    final taskFrac = hasTasks
        ? education.completedTasks / education.totalTasks
        : 0.0;
    final waterFrac = water.targetMl > 0 ? water.totalMl / water.targetMl : 0.0;
    final kcalFrac = health.dietTargetKcal > 0
        ? health.dietKcal / health.dietTargetKcal
        : 0.0;
    final heroFrac = hasTasks ? taskFrac : waterFrac;
    final heroPct = (heroFrac.clamp(0.0, 1.0) * 100).round();

    return LifeGlass(
      level: GlassLevel.hero,
      borderRadius: BorderRadius.circular(LifeTokens.radiusHero),
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LifeType.upperOf(context, s.goalsLabel),
              style: LifeType.label(context),
            ),
            const SizedBox(height: 8),
            Text(
              lifePercent(heroPct),
              key: const ValueKey('today-hero-value'),
              style: LifeType.hero(context),
            ),
            const SizedBox(height: 6),
            Text(
              hasTasks
                  ? s.tasksProgress(heroPct)
                  : '${s.waterName} ${lifePercent(heroPct)}',
              style: LifeType.caption(context),
            ),
            const SizedBox(height: 16),
            if (hasTasks)
              _GoalRow(
                name: s.tasksName,
                value: s.tasksValue(
                  education.completedTasks,
                  education.totalTasks,
                ),
                fraction: taskFrac,
              ),
            _GoalRow(
              name: s.waterName,
              value:
                  '${lifeGrouped(water.totalMl)} / ${lifeGrouped(water.targetMl)} ml',
              fraction: waterFrac,
            ),
            _GoalRow(
              name: s.caloriesIn,
              // Hedef tanımsızsa uydurma "/ 0" yazılmaz.
              value: health.dietTargetKcal > 0
                  ? '${lifeGrouped(health.dietKcal)} / ${lifeGrouped(health.dietTargetKcal)} kcal'
                  : '${lifeGrouped(health.dietKcal)} kcal',
              fraction: kcalFrac,
              last: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({
    required this.name,
    required this.value,
    required this.fraction,
    this.last = false,
  });
  final String name;
  final String value;
  final double fraction;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  name,
                  style: LifeType.body(
                    context,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: LifeType.numInline(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LifeBar(value: fraction, animate: true, semanticLabel: name),
        ],
      ),
    );
  }
}

/// Rutinler: yalnız gösterir. Tamamlama ve düzenleme sohbetten.
class _RoutinesCard extends ConsumerWidget {
  const _RoutinesCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(todayDateProvider);
    final routines = ref.watch(activeRoutinesProvider).value ?? const [];
    final done = ref.watch(daySummaryRoutinesProvider(date)).value ?? 0;
    return LifeCard(
      title: s.routines,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (routines.isEmpty)
            Text(s.routinesEmpty, style: LifeType.caption(context))
          else ...[
            Text(
              s.routinesDone(done, routines.length),
              style: LifeType.caption(context),
            ),
            const SizedBox(height: 4),
            for (var i = 0; i < routines.take(4).length; i++)
              LifeRow(
                title: routines[i].name,
                subtitle: RoutineFrequency.label(l10n, routines[i].frequency),
                onTap: () => context.push('/routines'),
                divider: i < routines.take(4).length - 1,
              ),
          ],
        ],
      ),
    );
  }
}
