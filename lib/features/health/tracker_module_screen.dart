import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/utils/icon_resolver.dart';
import 'package:lifeos/core/storage/hive_service.dart';

class TrackerModuleScreen extends ConsumerStatefulWidget {
  const TrackerModuleScreen({
    super.key,
    required this.title,
    required this.accent,
    required this.matcher,
  });

  final String title;
  final Color accent;
  final Tracker? Function(List<Tracker>) matcher;

  @override
  ConsumerState<TrackerModuleScreen> createState() =>
      _TrackerModuleScreenState();
}

class _TrackerModuleScreenState extends ConsumerState<TrackerModuleScreen> {
  @override
  Widget build(BuildContext context) {
    final trackers = ref.watch(trackersProvider);
    final entriesAll = ref.watch(trackerEntriesProvider);
    final reduceMotion = HiveService.readReduceMotion();
    final tracker = widget.matcher(trackers);

    if (tracker == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No tracker linked yet'),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => context.go('/trackers'),
                child: const Text('Open Trackers'),
              ),
            ],
          ),
        ),
      );
    }

    final entries = entriesAll
        .where((e) => e.trackerId == tracker.id && !e.isDeleted)
        .toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

    final series = _dailySeries(entries);
    final todayTotal = _sumToday(entries);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Kayıt ekle',
            onPressed: () => _openEntrySheet(context, ref, tracker),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _summaryHeader(tracker, todayTotal),
          const SizedBox(height: 12),
          if (!reduceMotion && series.isNotEmpty)
            Container(
              height: 80,
              decoration: BoxDecoration(
                color: widget.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                '${series.length} days tracked',
                style: TextStyle(color: widget.accent),
              ),
            ),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            Text(
              'No entries yet.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          else
            ...entries.map((e) => _entryTile(context, ref, tracker, e)),
        ],
      ),
    );
  }

  Widget _summaryHeader(Tracker tracker, double todayTotal) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: widget.accent.withValues(alpha: 0.2),
          child: Icon(
            iconFromCodePoint(tracker.iconCodePoint),
            color: widget.accent,
          ),
        ),
        title: Text(tracker.title),
        subtitle:
            Text('Today: ${todayTotal.toStringAsFixed(0)} ${tracker.unit}'),
      ),
    );
  }

  List<double> _dailySeries(List<TrackerEntry> entries) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 13));
    final map = <String, double>{};
    for (final e in entries) {
      if (e.entryDate.isBefore(start)) continue;
      final key = e.dateKey;
      map[key] = (map[key] ?? 0) + (e.valueNum ?? e.value);
    }
    final out = <double>[];
    for (int i = 0; i < 14; i++) {
      final d = start.add(Duration(days: i));
      final key = _dateKey(d);
      out.add(map[key] ?? 0);
    }
    return out;
  }

  double _sumToday(List<TrackerEntry> entries) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return entries
        .where((e) => e.entryDate == today)
        .map((e) => e.valueNum ?? e.value)
        .fold<double>(0, (a, b) => a + b);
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
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (isBoolean)
                    SwitchListTile(
                      value: boolValue,
                      title: const Text('Done'),
                      onChanged: (value) => setState(() => boolValue = value),
                    )
                  else if (isScale)
                    Column(
                      children: [
                        Slider(
                          value: scaleValue,
                          min: tracker.scaleMin ?? 0,
                          max: tracker.scaleMax ?? 10,
                          onChanged: (value) =>
                              setState(() => scaleValue = value),
                        ),
                        Text(scaleValue.toStringAsFixed(1)),
                      ],
                    )
                  else
                    TextField(
                      controller: valueController,
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: isText ? 'Text' : 'Value',
                      ),
                    ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(labelText: 'Note'),
                  ),
                  const SizedBox(height: 12),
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
    if (isBoolean) {
      if (entry == null) {
        await TrackerEntryWriter.addEntry(
          trackerId: tracker.id,
          occurredAt: selectedDate,
          valueBool: boolValue,
          note: noteController.text.trim(),
        );
      } else {
        await TrackerEntryWriter.updateEntry(
          id: entry.id,
          trackerId: tracker.id,
          valueBool: boolValue,
          note: noteController.text.trim(),
          occurredAt: selectedDate,
        );
      }
    } else if (isText) {
      if (entry == null) {
        await TrackerEntryWriter.addEntry(
          trackerId: tracker.id,
          occurredAt: selectedDate,
          valueText: valueController.text.trim(),
          note: noteController.text.trim(),
        );
      } else {
        await TrackerEntryWriter.updateEntry(
          id: entry.id,
          trackerId: tracker.id,
          valueText: valueController.text.trim(),
          note: noteController.text.trim(),
          occurredAt: selectedDate,
        );
      }
    } else if (isScale) {
      if (entry == null) {
        await TrackerEntryWriter.addEntry(
          trackerId: tracker.id,
          occurredAt: selectedDate,
          valueNum: scaleValue,
          note: noteController.text.trim(),
        );
      } else {
        await TrackerEntryWriter.updateEntry(
          id: entry.id,
          trackerId: tracker.id,
          valueNum: scaleValue,
          note: noteController.text.trim(),
          occurredAt: selectedDate,
        );
      }
    } else {
      final parsed = double.tryParse(
        valueController.text.trim().replaceAll(',', '.'),
      );
      if (parsed == null) return;
      if (entry == null) {
        await TrackerEntryWriter.addEntry(
          trackerId: tracker.id,
          occurredAt: selectedDate,
          valueNum: parsed,
          note: noteController.text.trim(),
        );
      } else {
        await TrackerEntryWriter.updateEntry(
          id: entry.id,
          trackerId: tracker.id,
          valueNum: parsed,
          note: noteController.text.trim(),
          occurredAt: selectedDate,
        );
      }
    }
    ref.read(appRefreshProvider.notifier).bump();
  }

  String _formatValue(Tracker tracker, TrackerEntry entry) {
    if (tracker.valueType == TrackerValueType.boolean) {
      return entry.valueBool == true ? 'Done' : 'Not done';
    }
    if (tracker.valueType == TrackerValueType.text) {
      return entry.valueText ?? '';
    }
    if (tracker.valueType == TrackerValueType.scale) {
      return '${entry.valueNum?.toStringAsFixed(1) ?? '0'} ${tracker.unit}';
    }
    return '${entry.valueNum?.toStringAsFixed(1) ?? entry.value.toStringAsFixed(1)} ${tracker.unit}';
  }

  String _formatDateTime(DateTime value) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${value.year}-${two(value.month)}-${two(value.day)} ${two(value.hour)}:${two(value.minute)}';
  }

  String _dateKey(DateTime dt) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)}';
  }
}

enum _EntryAction { edit, delete }
