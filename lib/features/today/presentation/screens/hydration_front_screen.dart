import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/day_entry_words.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/features/today/presentation/widgets/day_entry_open.dart';
import 'package:lifeos/features/today/presentation/widgets/health_front_page.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_saglik.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Bugün > Sağlık > Su (LIFE-UI-04). Ekran yalnız gösterir: bugünkü toplam,
/// hedef ve kayıtlar. +250/+500/+750, özel ml ve hedef seçimi sohbette.
/// L2-080: a tap on an entry opens it, to correct or delete it (undo after).
/// The entries of the [_earlierDays] days before stand below, by their date.
class HydrationFrontScreen extends ConsumerWidget {
  const HydrationFrontScreen({super.key});

  static const _earlierDays = 30;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(todayDateProvider);
    final vm = ref.watch(hydrationFrontVMProvider(date));

    // Told on every change of an entry, an earlier day's too.
    ref.watch(healthEntriesProvider(date));
    ref.watch(healthEntryChangesProvider);
    final today = DateTime(date.year, date.month, date.day);
    final before =
        ref
            .watch(dailyEntryRepositoryProvider)
            .listEntriesByDateRange(
              DateTime(today.year, today.month, today.day - _earlierDays),
              DateTime(today.year, today.month, today.day - 1),
              TrackerTypes.hydrationMl,
            )
            .where((e) => e.dateBucket.isBefore(today))
            .toList()
          ..sort((a, b) {
            final byDay = b.dateBucket.compareTo(a.dateBucket);
            return byDay != 0 ? byDay : b.createdAt.compareTo(a.createdAt);
          });
    final words = ref.watch(dayEntryWordsProvider).value ?? const {};
    final earlier = <DateTime, List<DailyEntry>>{};
    for (final e in before) {
      (earlier[e.dateBucket] ??= []).add(e);
    }

    String time(DateTime t) =>
        '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';

    Widget rows(List<DailyEntry> list) => Column(
      children: [
        for (final e in list)
          HealthKvRow(
            title: '${e.value.toInt()} ml',
            // The sentence it was made from, as Transactions shows it.
            subtitle: words[e.id],
            value: time(e.createdAt),
            divider: e != list.last,
            onTap: () => openDayEntry(
              context,
              ref,
              e,
              title: '${e.value.toInt()} ml',
              unit: 'ml',
              said: words[e.id],
            ),
          ),
      ],
    );

    return HealthFrontPage(
      title: l10n.todayHydrationTitle,
      children: [
        LifeHeroCard(
          label: s.waterToday,
          value: '${lifeGrouped(vm.totalMl)} ml',
          caption: '/ ${lifeGrouped(vm.targetMl)} ml',
          progress: vm.progress.clamp(0.0, 1.0),
        ),
        LifeCard(
          title:
              '${s.waterLogs} · '
              '${l10n.todayHydrationRecordCount(vm.entries.length)}',
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: vm.entries.isEmpty
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(s.waterEmpty, style: LifeType.body(context)),
                )
              : rows(vm.entries),
        ),
        for (final MapEntry(key: day, value: list) in earlier.entries)
          LifeCard(
            title: dayEntryDate(context, day),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: rows(list),
          ),
      ],
    );
  }
}
