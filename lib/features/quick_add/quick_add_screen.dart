import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/quick_add/presentation/quick_add_provider.dart';

class QuickAddScreen extends ConsumerWidget {
  const QuickAddScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pinned = ref.watch(pinnedTrackersProvider);
    final state = ref.watch(quickAddControllerProvider);
    final controller = ref.read(quickAddControllerProvider.notifier);
    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quick Add'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Date: ${_formatDate(today)}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          if (pinned.isEmpty)
            StateView.empty(
              title: 'No pinned categories',
              message: 'Pin categories to use Quick Add.',
            )
          else ...[
            FilledButton.icon(
              onPressed: () async {
                final result = await controller.addAll(
                  trackers: pinned,
                  date: today,
                );
                if (!context.mounted) return;
                if (result.entryIds.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nothing to add')),
                  );
                  return;
                }
                ref.read(appRefreshProvider.notifier).bump();
                _showUndo(
                  context,
                  ref,
                  result.entryIds,
                  'Added ${result.entryIds.length} entries',
                );
                if (result.hadInvalid) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invalid number')),
                  );
                }
              },
              icon: const Icon(Icons.playlist_add),
              label: const Text('Add All Filled'),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: pinned.length,
              itemBuilder: (context, index) {
                final tracker = pinned[index];
                final row = state.rows[tracker.id];
                return _row(
                  context,
                  ref,
                  tracker,
                  row,
                  controller,
                  today,
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    WidgetRef ref,
    Tracker tracker,
    QuickAddRowState? row,
    QuickAddController controller,
    DateTime date,
  ) {
    final valueText = row?.value ?? '';
    final noteText = row?.note ?? '';
    final showNote = row?.showNote ?? false;
    final boolValue = row?.boolValue ?? false;
    final error = row?.error;
    final isBoolean = tracker.valueType == TrackerValueType.boolean;
    final isText = tracker.valueType == TrackerValueType.text;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${tracker.title}${tracker.unit.isEmpty ? '' : ' • ${tracker.unit}'}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: 'Note',
                  icon: const Icon(Icons.sticky_note_2_outlined),
                  onPressed: () => controller.toggleNote(tracker.id),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (isBoolean)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Done'),
                value: boolValue,
                onChanged: (v) => controller.setBool(tracker.id, v),
              )
            else
              TextField(
                controller: TextEditingController(text: valueText)
                  ..selection =
                      TextSelection.collapsed(offset: valueText.length),
                keyboardType: isText
                    ? TextInputType.text
                    : const TextInputType.numberWithOptions(
                        signed: true,
                        decimal: true,
                      ),
                decoration: InputDecoration(
                  labelText: isText ? 'Text' : 'Value',
                  errorText: error,
                ),
                onChanged: (v) => controller.updateValue(tracker.id, v),
              ),
            if (isBoolean && error != null) ...[
              const SizedBox(height: 6),
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (showNote) ...[
              const SizedBox(height: 8),
              TextField(
                controller: TextEditingController(text: noteText)
                  ..selection =
                      TextSelection.collapsed(offset: noteText.length),
                decoration: const InputDecoration(labelText: 'Note'),
                onChanged: (v) => controller.updateNote(tracker.id, v),
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () async {
                  final result =
                      await controller.addOne(tracker: tracker, date: date);
                  if (!context.mounted) return;
                  if (result.entryId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(result.error ?? 'Invalid number')),
                    );
                    return;
                  }
                  controller.clearRow(tracker.id);
                  ref.read(appRefreshProvider.notifier).bump();
                  _showUndo(
                    context,
                    ref,
                    [result.entryId!],
                    'Added: ${tracker.title}',
                  );
                  _tryHaptic();
                },
                child: const Text('Add'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUndo(
    BuildContext context,
    WidgetRef ref,
    List<String> ids,
    String message,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () async {
            await ref.read(quickAddControllerProvider.notifier).undo(ids);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Undone')),
              );
            }
          },
        ),
      ),
    );
  }

  void _tryHaptic() {
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
  }

  String _formatDate(DateTime dt) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)}';
  }
}
