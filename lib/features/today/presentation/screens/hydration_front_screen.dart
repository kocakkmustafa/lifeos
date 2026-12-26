import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/health_front_page.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_saglik.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

/// Bugün > Sağlık > Su (LIFE-UI-04). Ekran yalnız gösterir: bugünkü toplam,
/// hedef ve kayıtlar. +250/+500/+750, özel ml ve hedef seçimi sohbette.
/// L2-080: a tap on an entry opens it, to correct or delete it (undo after).
class HydrationFrontScreen extends ConsumerWidget {
  const HydrationFrontScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(todayDateProvider);
    final vm = ref.watch(hydrationFrontVMProvider(date));

    String time(DateTime t) =>
        '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';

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
              : Column(
                  children: [
                    for (final e in vm.entries)
                      HealthKvRow(
                        title: '${e.value.toInt()} ml',
                        value: time(e.createdAt),
                        divider: e != vm.entries.last,
                        onTap: () => openSavedRecord(
                          context,
                          SavedRecordActions(
                            title: '${e.value.toInt()} ml',
                            value: e.value,
                            unit: 'ml',
                            correct: (v) => ref
                                .read(savedDayEntryChangeProvider)
                                .correct(e, v),
                            delete: () =>
                                ref.read(savedDayEntryChangeProvider).delete(e),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
