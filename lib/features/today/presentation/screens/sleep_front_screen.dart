import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/features/today/domain/logic/sleep_summary.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/health_front_page.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_saglik.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/today/health/sleep` — Gümüş Erik "Uyku ayrıntısı" (LIFE-UI-04).
/// Ekran yalnız okur: ortalama kahraman kartı, gece sütun grafiği (hedef 7 sa),
/// dün gece ayrıntısı ve içgörü. Kayıt sohbette yazılır.
/// Yapay zekâ sohbetinin yazdığı uyku (`healthDailyLogs.sleepHours`, saat) ->
/// gün başına dakika. Salt okur; veri yoksa ya da okunamazsa boş harita.
final aiSleepMinutesProvider = FutureProvider<Map<DateTime, double>>((
  ref,
) async {
  try {
    final logs = await ref
        .watch(healthReadRepositoryProvider)
        .getHealthDailyLogsPaginated(limit: 40);
    final out = <DateTime, double>{};
    for (final l in logs) {
      final d = DateTime.tryParse(l.date);
      if (d == null || l.sleepHours <= 0) continue;
      out[DateTime(d.year, d.month, d.day)] = l.sleepHours * 60;
    }
    return out;
  } catch (_) {
    return const {};
  }
});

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
    final repo = ref.watch(dailyEntryRepositoryProvider);

    final end = _day(date);
    final start = end.subtract(Duration(days: _days - 1));
    List<DailyEntry> range(String type) =>
        repo.listEntriesByDateRange(start, end, type);
    final tst = _byDay(range(TrackerTypes.sleepTstMin), start, end);
    // Sohbetin yazdığı süre: elle/izleyici kaydı olmayan günleri tamamlar.
    final ai = ref.watch(aiSleepMinutesProvider).value ?? const {};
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

    final labels = [
      for (var i = 0; i < days.length; i++)
        _days <= 7
            ? dayName(days[i])
            : ((i % 5 == 0 || i == days.length - 1) ? '${days[i].day}' : ''),
    ];
    final values = [for (final d in days) (tst[d] ?? 0) / 60];

    return HealthFrontPage(
      title: s.sleepDetail,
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
              children: [
                HealthKvRow(
                  title: s.sleepTotal,
                  value: s.hoursMinutes(tst[last]!),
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
