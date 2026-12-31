import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/health/domain/services/sleep_score_service.dart';
import 'package:lifeos/features/today/domain/logic/sleep_summary.dart';
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/day_entry_open.dart';
import 'package:lifeos/features/today/presentation/widgets/health_front_page.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_saglik.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/today/health/sleep` — Gümüş Erik "Uyku ayrıntısı" (LIFE-UI-04).
/// Ekran yalnız okur: ortalama kahraman kartı, gece sütun grafiği (hedef 7 sa),
/// dün gece ayrıntısı ve içgörü. Uyku iki kaynaktan okunur: `DailyEntry`
/// (`sleepTstMin`) ve sohbetin yazdığı `aiSleepMinutesProvider`.
/// L2-080: every day entry of the range opens, to correct or delete it; a
/// night known only from the day log has no entry of its own to open.
class SleepFrontScreen extends ConsumerStatefulWidget {
  const SleepFrontScreen({super.key});

  @override
  ConsumerState<SleepFrontScreen> createState() => _SleepFrontScreenState();
}

class _SleepFrontScreenState extends ConsumerState<SleepFrontScreen> {
  static const _targetMinutes = 7 * 60;
  int _days = 7;

  bool _isRecent(DateTime last, DateTime today) =>
      today.difference(last).inDays <= 1;

  DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  Map<DateTime, double> _byDay(
    List<DailyEntry> list,
    DateTime start,
    DateTime end,
  ) {
    final sorted = [...list]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final out = <DateTime, double>{};
    for (final e in sorted) {
      final d = _day(e.date);
      if (d.isBefore(start) || d.isAfter(end)) continue;
      out[d] = e.value;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(todayDateProvider);
    ref.watch(healthEntriesProvider(date));
    ref.watch(healthEntryChangesProvider);
    final repo = ref.watch(dailyEntryRepositoryProvider);

    final end = _day(date);
    final start = end.subtract(Duration(days: _days - 1));
    List<DailyEntry> range(String type) =>
        repo.listEntriesByDateRange(start, end, type);
    // Newest night first; of one night first the entry that counts (_byDay).
    final entries =
        [
          for (final e in range(TrackerTypes.sleepTstMin))
            if (!_day(e.date).isBefore(start) && !_day(e.date).isAfter(end)) e,
        ]..sort((a, b) {
          final byDay = _day(b.date).compareTo(_day(a.date));
          return byDay != 0 ? byDay : b.createdAt.compareTo(a.createdAt);
        });
    final tst = _byDay(entries, start, end);
    // Sohbetin yazdığı süre: elle/izleyici kaydı olmayan günleri tamamlar.
    // While a change is read, the copy before it is not shown: it can be old.
    final read = ref.watch(aiSleepMinutesProvider);
    final ai = (read.isReloading ? null : read.value) ?? const {};
    ai.forEach((d, m) {
      if (!d.isBefore(start) && !d.isAfter(end)) tst.putIfAbsent(d, () => m);
    });
    final tib = _byDay(range(TrackerTypes.sleepTibMin), start, end);
    final se = _byDay(range(TrackerTypes.sleepSePct), start, end);
    final waso = _byDay(range(TrackerTypes.sleepWasoMin), start, end);

    final days = [for (var i = 0; i < _days; i++) start.add(Duration(days: i))];
    final weekdays = [
      l10n.todayWeekdayShortMon,
      l10n.todayWeekdayShortTue,
      l10n.todayWeekdayShortWed,
      l10n.todayWeekdayShortThu,
      l10n.todayWeekdayShortFri,
      l10n.todayWeekdayShortSat,
      l10n.todayWeekdayShortSun,
    ];
    String dayName(DateTime d) => weekdays[d.weekday - 1];

    final summary = SleepSummary.compute(days, tst);
    final nights = summary.nights;
    final avg = summary.averageMinutes;
    final best = summary.best;
    final shortest = summary.shortest;
    final last = summary.last;
    // The entry behind the figure of the last night, never another one.
    final shown = entries
        .where((e) => _day(e.date) == last && e.value == tst[last])
        .firstOrNull;
    final others = [
      for (final e in entries)
        if (!identical(e, shown)) e,
    ];
    // L2-103: every night has its own score; one night is enough.
    int? scoreOf(DateTime d) => SleepScoreService.scoreNight(
      asleepMinutes: tst[d]!,
      inBedMinutes: tib[d],
      efficiencyPercent: se[d],
    );
    final lastScore = last == null ? null : scoreOf(last);
    // The other nights, newest first: every entry, and the nights that only
    // the day log knows.
    final entryDays = {for (final e in entries) _day(e.date)};
    final rows =
        <(DateTime, double, DailyEntry?)>[
          for (final e in others) (_day(e.date), e.value, e),
          for (final d in nights)
            if (d != last && !entryDays.contains(d)) (d, tst[d]!, null),
        ]..sort((a, b) {
          final byDay = b.$1.compareTo(a.$1);
          if (byDay != 0) return byDay;
          return b.$3!.createdAt.compareTo(
            a.$3!.createdAt,
          ); // two entries, one day
        });
    // The score stands at the entry that counts for its night (_byDay).
    String? scoreAt(int i) {
      final (d, minutes, _) = rows[i];
      final first = i == 0 || rows[i - 1].$1 != d;
      if (d == last || !first || minutes != tst[d]) return null;
      final score = scoreOf(d);
      if (score == null) return null;
      return '${s.sleepScore}: ${l10n.weeklyValueScore(score)}';
    }

    VoidCallback open(DailyEntry e) =>
        () => openDayEntry(
          context,
          ref,
          e,
          title:
              '${dayEntryDate(context, e.date)} · ${s.hoursMinutes(e.value)}',
          unit: s.hourUnit,
          perUnit: 60,
        );

    final labels = [
      for (var i = 0; i < days.length; i++)
        _days <= 7
            ? dayName(days[i])
            : ((i % 5 == 0 || i == days.length - 1) ? '${days[i].day}' : ''),
    ];
    final values = [for (final d in days) (tst[d] ?? 0) / 60];

    return HealthFrontPage(
      title: s.sleepDetail,
      chatLabel: s.chatAdd,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            LifeChip(
              label: s.week,
              selected: _days == 7,
              onTap: () => setState(() => _days = 7),
            ),
            LifeChip(
              label: s.month,
              selected: _days == 30,
              onTap: () => setState(() => _days = 30),
            ),
          ],
        ),
        if (nights.isEmpty)
          LifeCard(child: Text(s.sleepEmpty, style: LifeType.body(context)))
        else ...[
          LifeHeroCard(
            label: s.sleepAvgLabel(_days),
            value: s.hoursMinutes(avg),
            stats: [
              LifeHeroStat(
                '${s.sleepBest} · ${dayName(best!)}',
                s.hoursMinutes(tst[best]!),
              ),
              LifeHeroStat(
                '${s.sleepShortest} · ${dayName(shortest!)}',
                s.hoursMinutes(tst[shortest]!),
              ),
            ],
          ),
          LifeCard(
            title: _isRecent(last!, end)
                ? s.lastNight
                : s.lastRecordOf(last.day, last.month),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (lastScore != null)
                  HealthKvRow(
                    key: const Key('sleep_last_score'),
                    title: s.sleepScore,
                    subtitle: s.sleepScoreHow,
                    value: l10n.weeklyValueScore(lastScore),
                  ),
                HealthKvRow(
                  title: s.sleepTotal,
                  value: s.hoursMinutes(tst[last]!),
                  onTap: shown == null ? null : open(shown),
                ),
                if (tib[last] != null)
                  HealthKvRow(
                    title: s.sleepInBed,
                    value: s.hoursMinutes(tib[last]!),
                  ),
                if (se[last] != null)
                  HealthKvRow(
                    title: s.sleepEfficiency,
                    value: lifePercent(se[last]!),
                  ),
                if (waso[last] != null)
                  HealthKvRow(
                    title: s.sleepAwake,
                    value: s.hoursMinutes(waso[last]!),
                    divider: false,
                  ),
              ],
            ),
          ),
          LifeCard(
            title: '${s.sleepChartTitle(_days)} · ${s.sleepTarget7}',
            child: LifeColumnChart(
              values: values,
              labels: labels,
              target: 7,
              semanticLabel:
                  '${s.sleepChartTitle(_days)}: ${s.sleepAvgLabel(_days)} '
                  '${s.hoursMinutes(avg)}, ${s.sleepTarget7}',
            ),
          ),
          if (rows.isNotEmpty)
            LifeCard(
              key: const Key('sleep_other_nights'),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, (d, minutes, e)) in rows.indexed)
                    HealthKvRow(
                      title: dayEntryDate(context, d),
                      subtitle: scoreAt(i),
                      value: s.hoursMinutes(minutes),
                      divider: i < rows.length - 1,
                      onTap: e == null ? null : open(e),
                    ),
                ],
              ),
            ),
          if (nights.length >= 3)
            LifeInsightCard(
              tag: s.insightTag,
              text: avg < _targetMinutes
                  ? s.sleepInsightBelow(
                      ((1 - avg / _targetMinutes) * 100).round(),
                    )
                  : s.sleepInsightMeets(nights.length),
            ),
        ],
      ],
    );
  }
}
