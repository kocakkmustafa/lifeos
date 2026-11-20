import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/features/categories/varlik_b_parts.dart';
import 'package:lifeos/features/trackers/deleted_tracker_entries_screen.dart';
import 'package:lifeos/features/trackers/tracker_entry_display.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_varlik_b.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/trackers/:id` — Gümüş Erik (LIFE-UI-05, tuval Varlik3).
///
/// Okuma ekranı: izleyici ayarları ve kayıtları. Kayıt ekleme/düzeltme/silme
/// formu yoktur (sohbet izleyici kaydı yazmaz: "Sohbette sor"); silinmiş
/// kayıtlara geçiş ve oradaki "Geri al" kalır.
class TrackerDetailScreen extends ConsumerWidget {
  const TrackerDetailScreen({super.key, required this.trackerId});

  final String trackerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final tracker = ref.watch(trackerByIdProvider(trackerId));
    final entries =
        ref
            .watch(trackerEntriesProvider)
            .where((e) => e.trackerId == trackerId && !e.isDeleted)
            .toList()
          ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

    if (tracker == null) {
      return LifeScreenScaffold(
        title: l10n.trackerDetailTitle,
        showBack: true,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [VarlikBNote(s.trkNotFound)],
        ),
      );
    }

    final type = switch (tracker.valueType) {
      TrackerValueType.boolean => l10n.trackerDetailTypeBoolean,
      TrackerValueType.text => l10n.trackerDetailTypeText,
      TrackerValueType.scale => l10n.trackerDetailTypeScale,
      TrackerValueType.numeric =>
        tracker.unit.isEmpty
            ? l10n.trackerDetailTypeNumeric
            : l10n.trackerDetailTypeNumericWithUnit(tracker.unit),
    };
    final target = tracker.targetValue;
    final unit = tracker.unit.isEmpty ? '' : ' ${tracker.unit}';

    return LifeScreenScaffold(
      title: tracker.title,
      showBack: true,
      trailing: IconButton(
        key: const Key('tracker_deleted_entries'),
        tooltip: s.trkDeletedTitle,
        icon: Icon(Icons.restore_from_trash_outlined, color: p.accentText),
        constraints: const BoxConstraints(
          minWidth: kLifeTouchTarget,
          minHeight: kLifeTouchTarget,
        ),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DeletedTrackerEntriesScreen(trackerId: trackerId),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                VarlikBRow(title: s.trkType, value: type),
                if (target == null)
                  VarlikBRow(
                    title: s.trkTarget,
                    value: s.trkNoTarget,
                    divider: false,
                  )
                else ...[
                  VarlikBRow(
                    title: s.trkDirection,
                    value: switch (tracker.targetDirectionEnum) {
                      TargetDirection.atLeast => l10n.trackersDirectionAtLeast,
                      TargetDirection.atMost => l10n.trackersDirectionAtMost,
                      TargetDirection.exact => l10n.trackersDirectionExact,
                    },
                  ),
                  VarlikBRow(
                    title: s.trkTarget,
                    value: '${varlikBNumber(target)}$unit',
                  ),
                  VarlikBRow(
                    title: s.trkAggregation,
                    divider: false,
                    value: switch (tracker.aggregationEnum) {
                      TargetAggregation.sum => l10n.trackersAggregationSum,
                      TargetAggregation.avg => l10n.trackersAggregationAverage,
                      TargetAggregation.last => l10n.trackersAggregationLast,
                    },
                  ),
                ],
              ],
            ),
          ),
          VarlikBLabel(s.trkRecords),
          if (entries.isEmpty)
            VarlikBNote(s.trkNoEntries)
          else
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < entries.length; i++)
                    VarlikBRow(
                      key: ValueKey('tracker_entry_${entries[i].id}'),
                      title: formatTrackerEntryValue(l10n, tracker, entries[i]),
                      subtitle: [
                        formatTrackerEntryDateTime(entries[i].occurredAt),
                        if (entries[i].note?.isNotEmpty == true)
                          entries[i].note!,
                      ].join(' · '),
                      divider: i != entries.length - 1,
                    ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }
}
