import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/domain/category_models.dart';
import '../../core/services/app_refresh.dart';
import '../../core/services/category_providers.dart';

class TrackersScreen extends ConsumerStatefulWidget {
  const TrackersScreen({super.key});

  @override
  ConsumerState<TrackersScreen> createState() => _TrackersScreenState();
}

class _TrackersScreenState extends ConsumerState<TrackersScreen> {
  _TrackerView _view = _TrackerView.active;

  @override
  Widget build(BuildContext context) {
    final allTrackers = ref.watch(allTrackersProvider);
    final trackers = _view == _TrackerView.archived
        ? allTrackers.where((t) => t.isArchived).toList()
        : allTrackers.where((t) => !t.isArchived).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trackers'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
        actions: [
          IconButton(
            onPressed: () => _openTrackerSheet(context),
            icon: const Icon(Icons.add),
            tooltip: 'Add tracker',
            key: const Key('tracker_add_button'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<_TrackerView>(
            segments: const [
              ButtonSegment(value: _TrackerView.active, label: Text('Active')),
              ButtonSegment(value: _TrackerView.archived, label: Text('Archived')),
            ],
            selected: {_view},
            onSelectionChanged: (value) => setState(() => _view = value.first),
          ),
          const SizedBox(height: 8),
          if (trackers.isEmpty)
            Text(
              _view == _TrackerView.archived ? 'No archived trackers.' : 'No trackers yet.',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            )
          else
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: trackers.length,
              onReorder: (oldIndex, newIndex) async {
                if (newIndex > oldIndex) newIndex -= 1;
                final updated = [...trackers];
                final moved = updated.removeAt(oldIndex);
                updated.insert(newIndex, moved);
                for (int i = 0; i < updated.length; i++) {
                  final t = updated[i];
                  if (t.sortOrder != i) {
                    await TrackerWriter.updateTracker(
                      id: t.id,
                      title: t.title,
                      sortOrder: i,
                    );
                  }
                }
                ref.read(appRefreshProvider.notifier).bump();
              },
              itemBuilder: (context, index) {
                final tracker = trackers[index];
                return Card(
                  key: ValueKey(tracker.id),
                  child: ListTile(
                    key: ValueKey('tracker_item_${tracker.id}'),
                    leading: CircleAvatar(
                      backgroundColor: _parseColor(tracker.colorHex),
                      child: Icon(
                        IconData(tracker.iconCodePoint, fontFamily: tracker.iconFontFamily),
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    title: Text(tracker.title),
                    subtitle: Text(_typeLabel(tracker.valueType, tracker.unit)),
                    trailing: PopupMenuButton<_TrackerAction>(
                      key: ValueKey('tracker_menu_${tracker.id}'),
                      onSelected: (action) => _handleAction(context, tracker, action),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: _TrackerAction.edit,
                          child: Text('Edit'),
                        ),
                        PopupMenuItem(
                          value: _TrackerAction.archive,
                          child: Text(tracker.isArchived ? 'Unarchive' : 'Archive'),
                        ),
                      ],
                    ),
                    onTap: () => context.push('/trackers/${tracker.id}'),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    Tracker tracker,
    _TrackerAction action,
  ) async {
    switch (action) {
      case _TrackerAction.edit:
        await _openTrackerSheet(context, tracker: tracker);
      case _TrackerAction.archive:
        await TrackerWriter.updateTracker(
          id: tracker.id,
          title: tracker.title,
          isArchived: !tracker.isArchived,
        );
        ref.read(appRefreshProvider.notifier).bump();
    }
  }

  Future<void> _openTrackerSheet(
    BuildContext context, {
    Tracker? tracker,
  }) async {
    final titleController = TextEditingController(text: tracker?.title ?? '');
    final unitController = TextEditingController(text: tracker?.unit ?? '');
    final scaleMinController = TextEditingController(
      text: tracker?.scaleMin?.toString() ?? '',
    );
    final scaleMaxController = TextEditingController(
      text: tracker?.scaleMax?.toString() ?? '',
    );
    TrackerValueType valueType = tracker?.valueType ?? TrackerValueType.numeric;
    _ColorOption selectedColor = _colorOptions.firstWhere(
      (c) => c.hex == (tracker?.colorHex ?? _colorOptions.first.hex),
      orElse: () => _colorOptions.first,
    );
    _IconOption selectedIcon = _iconOptions.firstWhere(
      (i) => i.icon.codePoint == (tracker?.iconCodePoint ?? _iconOptions.first.icon.codePoint),
      orElse: () => _iconOptions.first,
    );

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
                    tracker == null ? 'New Tracker' : 'Edit Tracker',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('tracker_title_input'),
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<TrackerValueType>(
                    value: valueType,
                    items: TrackerValueType.values
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(_typeLabel(t, '')),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => valueType = value);
                    },
                    decoration: const InputDecoration(labelText: 'Value type'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('tracker_unit_input'),
                    controller: unitController,
                    decoration: const InputDecoration(labelText: 'Unit (optional)'),
                  ),
                  if (valueType == TrackerValueType.scale) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('tracker_scale_min_input'),
                            controller: scaleMinController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Scale min'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            key: const Key('tracker_scale_max_input'),
                            controller: scaleMaxController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Scale max'),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  DropdownButtonFormField<_IconOption>(
                    value: selectedIcon,
                    items: _iconOptions
                        .map(
                          (i) => DropdownMenuItem(
                            value: i,
                            child: Row(
                              children: [
                                Icon(i.icon, size: 18),
                                const SizedBox(width: 8),
                                Text(i.label),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => selectedIcon = value);
                    },
                    decoration: const InputDecoration(labelText: 'Icon'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<_ColorOption>(
                    value: selectedColor,
                    items: _colorOptions
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 8,
                                  backgroundColor: _parseColor(c.hex),
                                ),
                                const SizedBox(width: 8),
                                Text(c.name),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => selectedColor = value);
                    },
                    decoration: const InputDecoration(labelText: 'Color'),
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
                          key: const Key('tracker_save_button'),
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
    final title = titleController.text.trim();
    if (title.isEmpty) return;
    final unit = unitController.text.trim();
    final scaleMin = double.tryParse(scaleMinController.text.trim());
    final scaleMax = double.tryParse(scaleMaxController.text.trim());

    if (tracker == null) {
      final orderIndex = ref.read(allTrackersProvider).length;
      await TrackerWriter.createTracker(
        title: title,
        unit: unit,
        valueType: valueType,
        icon: selectedIcon.icon.codePoint.toString(),
        colorHex: selectedColor.hex,
        sortOrder: orderIndex,
        scaleMin: scaleMin,
        scaleMax: scaleMax,
      );
    } else {
      await TrackerWriter.updateTracker(
        id: tracker.id,
        title: title,
        unit: unit,
        valueType: valueType,
        icon: selectedIcon.icon.codePoint.toString(),
        colorHex: selectedColor.hex,
        scaleMin: scaleMin,
        scaleMax: scaleMax,
      );
    }
    ref.read(appRefreshProvider.notifier).bump();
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

  static Color _parseColor(String hex) {
    final normalized = hex.replaceAll('#', '');
    final value = int.parse('FF$normalized', radix: 16);
    return Color(value);
  }
}

enum _TrackerAction { edit, archive }

enum _TrackerView { active, archived }

class _ColorOption {
  final String name;
  final String hex;

  const _ColorOption(this.name, this.hex);
}

class _IconOption {
  final String label;
  final IconData icon;

  const _IconOption(this.label, this.icon);
}

const _colorOptions = [
  _ColorOption('Default', '#5B8DEF'),
  _ColorOption('Blue', '#2D9CDB'),
  _ColorOption('Green', '#4CAF50'),
  _ColorOption('Orange', '#FF8C42'),
  _ColorOption('Purple', '#9B51E0'),
  _ColorOption('Pink', '#EB5757'),
];

const _iconOptions = [
  _IconOption('Fitness', Icons.fitness_center),
  _IconOption('Food', Icons.restaurant),
  _IconOption('Money', Icons.account_balance_wallet),
  _IconOption('Read', Icons.menu_book),
  _IconOption('Mood', Icons.mood),
  _IconOption('Water', Icons.water_drop),
  _IconOption('Sleep', Icons.bedtime),
  _IconOption('Check', Icons.check_circle),
];
