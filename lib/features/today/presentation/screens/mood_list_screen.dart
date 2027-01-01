/// L2-080 — every saved mood of the person, newest first, opened from the
/// mood screen: one the person gave is corrected or deleted from its row, one
/// that came from a file is only deleted.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart'
    show moodHistoryProvider;
import 'package:lifeos/features/brain/presentation/brain_privacy_boundary.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart'
    show savedMoodChangeProvider;
import 'package:lifeos/features/today/domain/saved_mood_change.dart';
import 'package:lifeos/features/today/presentation/widgets/day_entry_open.dart'
    show dayEntryDate;
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/features/today/presentation/widgets/mood_recent_notes.dart'
    show moodEmojis;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/life_kit.dart' show LifeRow;
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

/// The moods of the account signed in, newest day first. It follows
/// [moodHistoryProvider], which every writer of a mood tells.
final savedMoodsProvider = FutureProvider.autoDispose<List<ShownMood>>((
  ref,
) async {
  final session = ref.watch(brainSessionProvider);
  ref.watch(moodHistoryProvider);
  final cells = await session.repository.queryCells(
    family: CellFamily.measurement,
    kind: 'mood',
  );
  return [
    for (final c in cells)
      if (SavedMoodChange.valueOf(c) != null)
        (owner: session.ownerRef, cell: c),
  ]..sort((a, b) => b.cell.occurredAt.compareTo(a.cell.occurredAt));
});

List<String> _names(AppLocalizations l) => [
  l.todayMoodLabelVeryBad,
  l.todayMoodLabelBad,
  l.todayMoodLabelNormal,
  l.todayMoodLabelGood,
  l.todayMoodLabelVeryGood,
];

/// The words written in the mood itself: they go and come back with it.
String? _notes(Cell c, AppLocalizations l) {
  final (note, thanks) = (
    '${c.data['note'] ?? ''}'.trim(),
    '${c.data['gratitude'] ?? ''}'.trim(),
  );
  final lines = [
    if (note.isNotEmpty) note,
    if (thanks.isNotEmpty) '${l.todayMoodGratitudeHeader}: $thanks',
  ];
  return lines.isEmpty ? null : lines.join('\n');
}

/// Opens [mood]: correct it to another of the five, or delete it; the value of
/// one that came from a file stays what the file says. The sheet
/// shows the sentence it was told with and the words written in it.
Future<void> openSavedMood(
  BuildContext context,
  WidgetRef ref,
  ShownMood mood,
) {
  final l = AppLocalizations.of(context)!;
  final change = ref.read(savedMoodChangeProvider);
  final value = SavedMoodChange.valueOf(mood.cell)!;
  final notes = _notes(mood.cell, l);
  return openSavedRecord(
    context,
    SavedRecordActions(
      title:
          '${dayEntryDate(context, mood.cell.occurredAt.toLocal())} · '
          '${_names(l)[value - 1]}',
      said: change
          .wordsOf(mood)
          .then<String?>((w) => w, onError: (Object _) => null)
          .then((w) => [?w, ?notes].join('\n'))
          .then((all) => all.isEmpty ? null : all),
      value: value.toDouble(),
      choices: _names(l),
      correct: SavedMoodChange.fromFile(mood.cell)
          ? null
          : (v) => change.correct(mood, v),
      delete: () => change.delete(mood),
    ),
  );
}

class MoodListScreen extends StatelessWidget {
  const MoodListScreen({super.key});

  @override
  Widget build(BuildContext context) => GlassScreenScaffold(
    title: AppLocalizations.of(context)!.todayMoodTitle,
    child: const BrainPrivacyBoundary(child: _MoodList()),
  );
}

class _MoodList extends ConsumerWidget {
  const _MoodList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final change = ref.watch(savedMoodChangeProvider);
    return ref
        .watch(savedMoodsProvider)
        .when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              EmptyState(message: l.error, icon: Icons.mood_outlined),
          data: (moods) => moods.isEmpty
              ? EmptyState(
                  message: l.todayMoodTrendEmpty,
                  icon: Icons.mood_outlined,
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  itemCount: moods.length,
                  itemBuilder: (context, i) {
                    final mood = moods[i];
                    final value = SavedMoodChange.valueOf(mood.cell)!;
                    final opens = change.covers(mood.cell);
                    return Row(
                      children: [
                        ExcludeSemantics(
                          child: Text(
                            moodEmojis[value - 1],
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                        const SizedBox(width: LifeTokens.space3),
                        Expanded(
                          child: LifeRow(
                            key: ValueKey(mood.cell.id),
                            title: _names(l)[value - 1],
                            subtitle: [
                              dayEntryDate(
                                context,
                                mood.cell.occurredAt.toLocal(),
                              ),
                              ?_notes(mood.cell, l),
                            ].join('\n'),
                            onTap: opens
                                ? () => openSavedMood(context, ref, mood)
                                : null,
                          ),
                        ),
                      ],
                    );
                  },
                ),
        );
  }
}
