import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/domain/category_models.dart';
import '../../core/services/app_refresh.dart';
import '../../core/services/category_providers.dart';
import '../../core/navigation/nav_index_provider.dart';
import 'presentation/home_summary_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, bool> _boolValues = {};

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(homeTodaySummaryProvider);
    final trackers = ref.watch(trackersProvider);
    final entries = ref.watch(trackerEntriesProvider);

    final recentTrackerIds = _recentTrackerIds(entries);
    final quickAddTrackers = _pickTrackers(trackers, recentTrackerIds, max: 3);
    final pinnedTrackers = _pickTrackers(trackers, recentTrackerIds, max: 6);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
      ),
      body: ListView(
        key: const Key('home_scroll'),
        padding: const EdgeInsets.all(16),
        children: [
          _todaySummaryCard(summary),
          const SizedBox(height: 16),
          _sectionTitle('Quick Add'),
          const SizedBox(height: 8),
          if (quickAddTrackers.isEmpty)
            Text(
              'No trackers yet.',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            )
          else
            ...quickAddTrackers.map((t) => _quickAddRow(context, t)),
          const SizedBox(height: 16),
          _sectionTitle('Pinned / Recent Trackers'),
          const SizedBox(height: 8),
          _trackerGrid(context, pinnedTrackers),
          const SizedBox(height: 16),
          _sectionTitle('Weekly / Monthly'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _navCard(context, 'Weekly', Icons.calendar_view_week, '/weekly')),
              const SizedBox(width: 12),
              Expanded(child: _navCard(context, 'Monthly', Icons.calendar_month, '/monthly')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _todaySummaryCard(HomeTodaySummary summary) {
    return Card(
      child: InkWell(
        onTap: () => ref.read(navIndexProvider.notifier).setIndex(1),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Today Summary',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              _summaryRow('Entries today', summary.entriesCount.toString()),
              _summaryRow('Trackers updated', summary.trackersUpdated.toString()),
              _summaryRow(
                'Last entry',
                summary.lastEntryAt == null
                    ? '—'
                    : _formatTime(summary.lastEntryAt!),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _quickAddRow(BuildContext context, Tracker tracker) {
    final controller = _controllers.putIfAbsent(
      tracker.id,
      () => TextEditingController(),
    );
    _boolValues.putIfAbsent(tracker.id, () => false);
    final isBoolean = tracker.valueType == TrackerValueType.boolean;
    final isText = tracker.valueType == TrackerValueType.text;

    return Card(
      key: ValueKey(tracker.id),
      child: InkWell(
        onTap: () => _openEntrySheet(context, tracker),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: _parseColor(tracker.colorHex),
                child: Icon(
                  IconData(tracker.iconCodePoint, fontFamily: tracker.iconFontFamily),
                  size: 14,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tracker.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              if (isBoolean)
                Switch(
                  value: _boolValues[tracker.id] ?? false,
                  onChanged: (v) => setState(() => _boolValues[tracker.id] = v),
                )
              else
                SizedBox(
                  width: 90,
                  child: TextField(
                    controller: controller,
                    keyboardType: isText
                        ? TextInputType.text
                        : const TextInputType.numberWithOptions(
                            signed: true,
                            decimal: true,
                          ),
                    decoration: InputDecoration(
                      hintText: isText ? 'Text' : '0${tracker.unit.isEmpty ? '' : ' ${tracker.unit}'}',
                      isDense: true,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () async {
                  await _saveQuickAdd(tracker, controller.text, _boolValues[tracker.id] ?? false);
                  controller.clear();
                  setState(() => _boolValues[tracker.id] = false);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _trackerGrid(BuildContext context, List<Tracker> trackers) {
    if (trackers.isEmpty) {
      return Text(
        'No recent trackers.',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      );
    }
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: trackers.map((tracker) {
        return InkWell(
          onTap: () => context.push('/trackers/${tracker.id}'),
          child: Container(
            width: (MediaQuery.of(context).size.width - 52) / 2,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _parseColor(tracker.colorHex).withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: _parseColor(tracker.colorHex),
                  child: Icon(
                    IconData(tracker.iconCodePoint, fontFamily: tracker.iconFontFamily),
                    size: 14,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tracker.title,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _navCard(BuildContext context, String label, IconData icon, String route) {
    return Card(
      child: InkWell(
        onTap: () => context.push(route),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon),
              const SizedBox(width: 10),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
    );
  }

  Future<void> _saveQuickAdd(
    Tracker tracker,
    String input,
    bool boolValue,
  ) async {
    double? valueNum;
    bool? valueBool;
    String? valueText;

    switch (tracker.valueType) {
      case TrackerValueType.boolean:
        valueBool = boolValue;
        break;
      case TrackerValueType.text:
        valueText = input.trim();
        if (valueText.isEmpty) return;
        break;
      case TrackerValueType.scale:
      case TrackerValueType.numeric:
      default:
        valueNum = _parseNumber(input);
        break;
    }

    await TrackerEntryWriter.addEntry(
      trackerId: tracker.id,
      occurredAt: DateTime.now(),
      valueNum: valueNum,
      valueBool: valueBool,
      valueText: valueText,
      note: null,
      meta: const {'source': 'quick_add'},
    );
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> _openEntrySheet(BuildContext context, Tracker tracker) async {
    final isBoolean = tracker.valueType == TrackerValueType.boolean;
    final isText = tracker.valueType == TrackerValueType.text;
    final isScale = tracker.valueType == TrackerValueType.scale;
    final valueController = TextEditingController();
    final noteController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    bool boolValue = false;
    double scaleValue = tracker.scaleMin ?? 0.0;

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
                    'Add Entry • ${tracker.title}',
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
                            lastDate: DateTime.now().add(const Duration(days: 1)),
                          );
                          if (picked != null) {
                            setState(() => selectedDate = picked);
                          }
                        },
                        child: const Text('Pick date'),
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
                    controller: noteController,
                    decoration: const InputDecoration(labelText: 'Note (optional)'),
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
    await TrackerEntryWriter.addEntry(
      trackerId: tracker.id,
      occurredAt: selectedDate,
      valueNum: valueNum,
      valueBool: valueBool,
      valueText: valueText,
      note: noteController.text.trim(),
      meta: const {'source': 'quick_add'},
    );
    ref.read(appRefreshProvider.notifier).bump();
  }

  List<String> _recentTrackerIds(List<TrackerEntry> entries) {
    final sorted = [...entries]
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    final ids = <String>[];
    for (final entry in sorted) {
      if (!ids.contains(entry.trackerId)) {
        ids.add(entry.trackerId);
      }
      if (ids.length >= 6) break;
    }
    return ids;
  }

  List<Tracker> _pickTrackers(
    List<Tracker> all,
    List<String> recentIds, {
    required int max,
  }) {
    final byId = {for (final t in all) t.id: t};
    final out = <Tracker>[];
    for (final id in recentIds) {
      final t = byId[id];
      if (t != null) out.add(t);
      if (out.length >= max) return out;
    }
    for (final t in all) {
      if (!out.contains(t)) out.add(t);
      if (out.length >= max) break;
    }
    return out;
  }

  String _formatTime(DateTime dt) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(dt.hour)}:${two(dt.minute)}';
  }

  String _formatDateTime(DateTime dt) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
  }

  double _parseNumber(String input) {
    final normalized = input.trim().replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0.0;
  }

  Color _parseColor(String hex) {
    final normalized = hex.replaceAll('#', '');
    final value = int.parse('FF$normalized', radix: 16);
    return Color(value);
  }
}
