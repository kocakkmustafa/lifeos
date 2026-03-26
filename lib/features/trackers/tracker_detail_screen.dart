// ignore_for_file: unreachable_switch_default
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/utils/icon_resolver.dart';

class TrackerDetailScreen extends ConsumerWidget {
  const TrackerDetailScreen({super.key, required this.trackerId});

  final String trackerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracker = ref.watch(trackerByIdProvider(trackerId));
    final allEntries = ref.watch(trackerEntriesProvider);
    final entries = allEntries
        .where((e) => e.trackerId == trackerId && !e.isDeleted)
        .toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

    if (tracker == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Tracker'),
          leading: Navigator.of(context).canPop()
              ? BackButton(onPressed: () => Navigator.of(context).maybePop())
              : null,
        ),
        body: const Center(child: Text('Tracker not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(tracker.title),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
        actions: [
          IconButton(
            onPressed: () => _openEntrySheet(context, ref, tracker),
            icon: const Icon(Icons.add),
            tooltip: 'Add entry',
            key: const Key('tracker_add_entry'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _trackerHeader(tracker),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            Text(
              'No entries yet.',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            )
          else
            ...entries.map((entry) => _entryTile(context, ref, tracker, entry)),
        ],
      ),
    );
  }

  Widget _trackerHeader(Tracker tracker) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _parseColor(tracker.colorHex),
          child: Icon(
            iconFromCodePoint(tracker.iconCodePoint),
            color: Colors.white,
            size: 18,
          ),
        ),
        title: Text(tracker.title),
        subtitle: Text(_typeLabel(tracker.valueType, tracker.unit)),
      ),
    );
  }

  Widget _entryTile(
    BuildContext context,
    WidgetRef ref,
    Tracker tracker,
    TrackerEntry entry,
  ) {
    final valueLabel = _formatValue(tracker, entry);
    return Card(
      child: ListTile(
        title: Text(valueLabel),
        subtitle: Text(_formatDateTime(entry.occurredAt)),
        trailing: PopupMenuButton<_EntryAction>(
          onSelected: (action) =>
              _handleEntryAction(context, ref, tracker, entry, action),
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: _EntryAction.edit,
              child: Text('Edit'),
            ),
            PopupMenuItem(
              value: _EntryAction.delete,
              child: Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleEntryAction(
    BuildContext context,
    WidgetRef ref,
    Tracker tracker,
    TrackerEntry entry,
    _EntryAction action,
  ) async {
    switch (action) {
      case _EntryAction.edit:
        await _openEntrySheet(context, ref, tracker, entry: entry);
      case _EntryAction.delete:
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete entry?'),
            content:
                const Text('This will remove the entry from your tracker.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        if (ok == true) {
          await TrackerEntryWriter.deleteEntry(entry.id);
          ref.read(appRefreshProvider.notifier).bump();
        }
    }
  }

  Future<void> _openEntrySheet(
    BuildContext context,
    WidgetRef ref,
    Tracker tracker, {
    TrackerEntry? entry,
  }) async {
    final isBoolean = tracker.valueType == TrackerValueType.boolean;
    final isText = tracker.valueType == TrackerValueType.text;
    final isScale = tracker.valueType == TrackerValueType.scale;
    final valueController = TextEditingController(
      text: entry == null
          ? ''
          : (isText
              ? (entry.valueText ?? '')
              : (entry.valueNum ?? entry.value).toString()),
    );
    final noteController = TextEditingController(text: entry?.note ?? '');
    DateTime selectedDate = entry == null ? DateTime.now() : entry.occurredAt;
    bool boolValue = entry?.valueBool ?? ((entry?.value ?? 0) > 0);
    double scaleValue = entry?.valueNum ?? tracker.scaleMin ?? 0.0;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    entry == null ? 'New Entry' : 'Edit Entry',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: Text(_formatDateTime(selectedDate))),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2000),
                            lastDate:
                                DateTime.now().add(const Duration(days: 1)),
                          );
                          if (picked != null) {
                            setState(() => selectedDate = picked);
                          }
                        },
                        child: const Text('Pick date'),
                      ),
                      TextButton(
                        onPressed: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(selectedDate),
                          );
                          if (time != null) {
                            setState(() {
                              selectedDate = DateTime(
                                selectedDate.year,
                                selectedDate.month,
                                selectedDate.day,
                                time.hour,
                                time.minute,
                              );
                            });
                          }
                        },
                        child: const Text('Pick time'),
                      ),
                    ],
                  ),
                  if (isBoolean)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Done'),
                      value: boolValue,
                      onChanged: (v) => setState(() => boolValue = v),
                    )
                  else if (isScale)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Value (${tracker.unit})'),
                        Slider(
                          value: scaleValue,
                          min: tracker.scaleMin ?? 0,
                          max: tracker.scaleMax ?? 10,
                          divisions: 20,
                          label: scaleValue.toStringAsFixed(1),
                          onChanged: (v) => setState(() => scaleValue = v),
                        ),
                      ],
                    )
                  else
                    TextField(
                      key: const Key('entry_value_input'),
                      controller: valueController,
                      keyboardType: isText
                          ? TextInputType.text
                          : const TextInputType.numberWithOptions(
                              signed: true,
                              decimal: true,
                            ),
                      decoration: InputDecoration(
                        labelText: isText
                            ? 'Text'
                            : 'Value${tracker.unit.isEmpty ? '' : ' (${tracker.unit})'}',
                      ),
                    ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const Key('entry_note_input'),
                    controller: noteController,
                    decoration:
                        const InputDecoration(labelText: 'Note (optional)'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          key: const Key('entry_save_button'),
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Save'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );

    if (saved != true) return;
    double? valueNum;
    bool? valueBool;
    String? valueText;
    if (isBoolean) {
      valueBool = boolValue;
    } else if (isText) {
      valueText = valueController.text.trim();
    } else if (isScale) {
      valueNum = scaleValue;
    } else {
      valueNum = _parseNumber(valueController.text);
    }

    if (entry == null) {
      await TrackerEntryWriter.addEntry(
        trackerId: tracker.id,
        occurredAt: selectedDate,
        valueNum: valueNum,
        valueBool: valueBool,
        valueText: valueText,
        note: noteController.text.trim(),
      );
    } else {
      await TrackerEntryWriter.updateEntry(
        id: entry.id,
        trackerId: tracker.id,
        occurredAt: selectedDate,
        valueNum: valueNum,
        valueBool: valueBool,
        valueText: valueText,
        note: noteController.text.trim(),
        createdAtEpochMs: entry.createdAtEpochMs,
      );
    }
    ref.read(appRefreshProvider.notifier).bump();
  }

  String _formatValue(Tracker tracker, TrackerEntry entry) {
    switch (tracker.valueType) {
      case TrackerValueType.boolean:
        return entry.valueBool == true ? 'Done' : 'Not done';
      case TrackerValueType.text:
        return entry.valueText?.isNotEmpty == true ? entry.valueText! : 'Text';
      case TrackerValueType.scale:
      case TrackerValueType.numeric:
      default:
        final value = entry.valueNum ?? entry.value;
        return '${value.toStringAsFixed(2)}${tracker.unit.isEmpty ? '' : ' ${tracker.unit}'}';
    }
  }

  String _typeLabel(TrackerValueType type, String unit) {
    switch (type) {
      case TrackerValueType.boolean:
        return 'Boolean';
      case TrackerValueType.text:
        return 'Text';
      case TrackerValueType.scale:
        return 'Scale';
      case TrackerValueType.numeric:
      default:
        return unit.isEmpty ? 'Numeric' : 'Numeric ($unit)';
    }
  }

  double? _parseNumber(String input) {
    final normalized = input.trim().replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  String _formatDateTime(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $h:$min';
  }

  static Color _parseColor(String hex) {
    final normalized = hex.replaceAll('#', '');
    final value = int.parse('FF$normalized', radix: 16);
    return Color(value);
  }
}

enum _EntryAction { edit, delete }
