// ignore_for_file: unreachable_switch_default
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/utils/icon_resolver.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';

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
              ButtonSegment(
                  value: _TrackerView.archived, label: Text('Archived')),
            ],
            selected: {_view},
            onSelectionChanged: (value) => setState(() => _view = value.first),
          ),
          const SizedBox(height: 8),
          if (trackers.isEmpty)
            Text(
              _view == _TrackerView.archived
                  ? 'No archived trackers.'
                  : 'No trackers yet.',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            )
          else
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: trackers.length,
              // ignore: deprecated_member_use — ReorderableListView.onReorder deprecated in Flutter 3.44+ (CI); kept for 3.41 local-dev compat. Migrate to onReorderItem once local+CI Flutter align.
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
                        iconFromCodePoint(tracker.iconCodePoint),
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    title: Text(tracker.title),
                    subtitle: Text(_typeLabel(tracker.valueType, tracker.unit)),
                    trailing: PopupMenuButton<_TrackerAction>(
                      key: ValueKey('tracker_menu_${tracker.id}'),
                      onSelected: (action) =>
                          _handleAction(context, tracker, action),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: _TrackerAction.edit,
                          child: Text('Edit'),
                        ),
                        PopupMenuItem(
                          value: tracker.pinnedRank == null
                              ? _TrackerAction.pin
                              : _TrackerAction.unpin,
                          child: Text(
                              tracker.pinnedRank == null ? 'Pin' : 'Unpin'),
                        ),
                        if (tracker.pinnedRank != null) ...[
                          const PopupMenuItem(
                            value: _TrackerAction.moveUp,
                            child: Text('Move pinned up'),
                          ),
                          const PopupMenuItem(
                            value: _TrackerAction.moveDown,
                            child: Text('Move pinned down'),
                          ),
                        ],
                        PopupMenuItem(
                          value: _TrackerAction.archive,
                          child: Text(
                              tracker.isArchived ? 'Unarchive' : 'Archive'),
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
      case _TrackerAction.pin:
        await _pinTracker(context, tracker);
      case _TrackerAction.unpin:
        await _unpinTracker(tracker);
      case _TrackerAction.moveUp:
        await _movePinned(tracker, -1);
      case _TrackerAction.moveDown:
        await _movePinned(tracker, 1);
      case _TrackerAction.archive:
        final nextArchived = !tracker.isArchived;
        await TrackerWriter.updateTracker(
          id: tracker.id,
          title: tracker.title,
          isArchived: nextArchived,
          pinnedRank: nextArchived ? null : tracker.pinnedRank,
          setPinnedRank: nextArchived,
        );
        ref.read(appRefreshProvider.notifier).bump();
    }
  }

  List<Tracker> _pinned(List<Tracker> all) {
    final items =
        all.where((t) => t.pinnedRank != null && !t.isArchived).toList();
    items.sort((a, b) => a.pinnedRank!.compareTo(b.pinnedRank!));
    return items;
  }

  Future<void> _pinTracker(BuildContext context, Tracker tracker) async {
    final all = ref.read(allTrackersProvider);
    final pinned = _pinned(all);
    if (pinned.length >= 6) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Max 6 pinned')),
        );
      }
      return;
    }
    final nextRank = pinned.isEmpty ? 0 : pinned.last.pinnedRank! + 1;
    await TrackerWriter.updateTracker(
      id: tracker.id,
      title: tracker.title,
      pinnedRank: nextRank,
      setPinnedRank: true,
    );
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> _unpinTracker(Tracker tracker) async {
    await TrackerWriter.updateTracker(
      id: tracker.id,
      title: tracker.title,
      pinnedRank: null,
      setPinnedRank: true,
    );
    final all = ref.read(allTrackersProvider);
    final pinned = all
        .where((t) => t.pinnedRank != null && t.id != tracker.id)
        .toList()
      ..sort((a, b) => a.pinnedRank!.compareTo(b.pinnedRank!));
    await _reindexPinned(pinned);
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> _movePinned(Tracker tracker, int direction) async {
    if (tracker.pinnedRank == null) return;
    final all = ref.read(allTrackersProvider);
    final pinned = _pinned(all);
    final index = pinned.indexWhere((t) => t.id == tracker.id);
    if (index == -1) return;
    final nextIndex = index + direction;
    if (nextIndex < 0 || nextIndex >= pinned.length) return;
    final temp = pinned[index];
    pinned[index] = pinned[nextIndex];
    pinned[nextIndex] = temp;
    await _reindexPinned(pinned);
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> _reindexPinned(List<Tracker> pinned) async {
    for (int i = 0; i < pinned.length; i++) {
      final tracker = pinned[i];
      if (tracker.pinnedRank == i) continue;
      await TrackerWriter.updateTracker(
        id: tracker.id,
        title: tracker.title,
        pinnedRank: i,
        setPinnedRank: true,
      );
    }
  }

  Future<void> _openTrackerSheet(
    BuildContext context, {
    Tracker? tracker,
  }) async {
    // Plus gate: free users get up to 5 active custom trackers.
    if (tracker == null) {
      final activeCount =
          ref.read(allTrackersProvider).where((t) => !t.isArchived).length;
      if (activeCount >= 5 &&
          !ref
              .read(premiumServiceProvider)
              .hasAccess(PremiumFeature.unlimitedTrackers)) {
        await showPaywall(context, contextLabel: 'Trackers');
        return;
      }
    }
    final titleController = TextEditingController(text: tracker?.title ?? '');
    final unitController = TextEditingController(text: tracker?.unit ?? '');
    final scaleMinController = TextEditingController(
      text: tracker?.scaleMin?.toString() ?? '',
    );
    final scaleMaxController = TextEditingController(
      text: tracker?.scaleMax?.toString() ?? '',
    );
    final targetValueController = TextEditingController(
      text: tracker?.targetValue?.toString() ?? '',
    );
    TrackerValueType valueType = tracker?.valueType ?? TrackerValueType.numeric;
    TargetDirection targetDirection =
        tracker?.targetDirectionEnum ?? TargetDirection.atLeast;
    TargetAggregation aggregation =
        tracker?.aggregationEnum ?? TargetAggregation.sum;
    bool targetEnabled = tracker?.targetValue != null;
    _ColorOption selectedColor = _colorOptions.firstWhere(
      (c) => c.hex == (tracker?.colorHex ?? _colorOptions.first.hex),
      orElse: () => _colorOptions.first,
    );
    _IconOption selectedIcon = _iconOptions.firstWhere(
      (i) =>
          i.icon.codePoint ==
          (tracker?.iconCodePoint ?? _iconOptions.first.icon.codePoint),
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
                    initialValue: valueType,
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
                    decoration:
                        const InputDecoration(labelText: 'Unit (optional)'),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Enable target'),
                    value: targetEnabled,
                    onChanged: (v) => setState(() => targetEnabled = v),
                  ),
                  if (targetEnabled) ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: targetValueController,
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                        decimal: true,
                      ),
                      decoration:
                          const InputDecoration(labelText: 'Target value'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<TargetDirection>(
                      initialValue: targetDirection,
                      items: const [
                        DropdownMenuItem(
                          value: TargetDirection.atLeast,
                          child: Text('At least'),
                        ),
                        DropdownMenuItem(
                          value: TargetDirection.atMost,
                          child: Text('At most'),
                        ),
                        DropdownMenuItem(
                          value: TargetDirection.exact,
                          child: Text('Exact'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => targetDirection = value);
                        }
                      },
                      decoration:
                          const InputDecoration(labelText: 'Target direction'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<TargetAggregation>(
                      initialValue: aggregation,
                      items: const [
                        DropdownMenuItem(
                          value: TargetAggregation.sum,
                          child: Text('Sum'),
                        ),
                        DropdownMenuItem(
                          value: TargetAggregation.avg,
                          child: Text('Average'),
                        ),
                        DropdownMenuItem(
                          value: TargetAggregation.last,
                          child: Text('Last'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => aggregation = value);
                      },
                      decoration:
                          const InputDecoration(labelText: 'Aggregation'),
                    ),
                  ],
                  if (valueType == TrackerValueType.scale) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('tracker_scale_min_input'),
                            controller: scaleMinController,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Scale min'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            key: const Key('tracker_scale_max_input'),
                            controller: scaleMaxController,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Scale max'),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  DropdownButtonFormField<_IconOption>(
                    initialValue: selectedIcon,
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
                    initialValue: selectedColor,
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
    final targetValue = targetEnabled
        ? double.tryParse(targetValueController.text.replaceAll(',', '.'))
        : null;
    if (targetEnabled && targetValue == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid target value')),
        );
      }
      return;
    }

    if (tracker == null) {
      final orderIndex = ref.read(allTrackersProvider).length;
      try {
        final id = await TrackerWriter.createTracker(
          title: title,
          unit: unit,
          valueType: valueType,
          icon: selectedIcon.icon.codePoint.toString(),
          colorHex: selectedColor.hex,
          sortOrder: orderIndex,
          scaleMin: scaleMin,
          scaleMax: scaleMax,
          targetValue: targetValue,
          targetDirection: targetDirection.name,
          aggregation: aggregation.name,
        );
        if (targetValue != null) {
          await HiveService.appendLog({
            'level': 'info',
            'tag': 'target',
            'message': 'target_updated',
            'timestamp': DateTime.now().toIso8601String(),
            'data': {
              'categoryId': id,
              'value': targetValue,
              'direction': targetDirection.name,
              'aggregation': aggregation.name,
            },
          });
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
        return;
      }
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
        targetValue: targetValue,
        targetDirection: targetDirection.name,
        aggregation: aggregation.name,
        setTarget: true,
      );
      await HiveService.appendLog({
        'level': 'info',
        'tag': 'target',
        'message': 'target_updated',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {
          'categoryId': tracker.id,
          'value': targetValue,
          'direction': targetDirection.name,
          'aggregation': aggregation.name,
        },
      });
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

enum _TrackerAction { edit, pin, unpin, moveUp, moveDown, archive }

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
