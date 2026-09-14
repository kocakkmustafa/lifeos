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
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class TrackersScreen extends ConsumerStatefulWidget {
  const TrackersScreen({super.key});

  @override
  ConsumerState<TrackersScreen> createState() => _TrackersScreenState();
}

class _TrackersScreenState extends ConsumerState<TrackersScreen> {
  _TrackerView _view = _TrackerView.active;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allTrackers = ref.watch(allTrackersProvider);
    final trackers = _view == _TrackerView.archived
        ? allTrackers.where((t) => t.isArchived).toList()
        : allTrackers.where((t) => !t.isArchived).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.trackersTitle),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
        actions: [
          IconButton(
            onPressed: () => _openTrackerSheet(context),
            icon: const Icon(Icons.add),
            tooltip: l10n.trackersAddTooltip,
            key: const Key('tracker_add_button'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<_TrackerView>(
            segments: [
              ButtonSegment(
                value: _TrackerView.active,
                label: Text(l10n.trackersSegmentActive),
              ),
              ButtonSegment(
                value: _TrackerView.archived,
                label: Text(l10n.trackersSegmentArchived),
              ),
            ],
            selected: {_view},
            onSelectionChanged: (value) => setState(() => _view = value.first),
          ),
          const SizedBox(height: 8),
          if (trackers.isEmpty)
            Text(
              _view == _TrackerView.archived
                  ? l10n.trackersEmptyArchived
                  : l10n.trackersEmptyActive,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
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
                        color: LifePalette.contrastingInk(
                          _parseColor(tracker.colorHex),
                        ),
                        size: 18,
                      ),
                    ),
                    title: Text(tracker.title),
                    subtitle: Text(
                      _typeLabel(l10n, tracker.valueType, tracker.unit),
                    ),
                    trailing: PopupMenuButton<_TrackerAction>(
                      key: ValueKey('tracker_menu_${tracker.id}'),
                      onSelected: (action) =>
                          _handleAction(context, tracker, action),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: _TrackerAction.edit,
                          child: Text(l10n.trackersMenuEdit),
                        ),
                        PopupMenuItem(
                          value: tracker.pinnedRank == null
                              ? _TrackerAction.pin
                              : _TrackerAction.unpin,
                          child: Text(
                            tracker.pinnedRank == null
                                ? l10n.trackersMenuPin
                                : l10n.trackersMenuUnpin,
                          ),
                        ),
                        if (tracker.pinnedRank != null) ...[
                          PopupMenuItem(
                            value: _TrackerAction.moveUp,
                            child: Text(l10n.trackersMenuMoveUp),
                          ),
                          PopupMenuItem(
                            value: _TrackerAction.moveDown,
                            child: Text(l10n.trackersMenuMoveDown),
                          ),
                        ],
                        PopupMenuItem(
                          value: _TrackerAction.archive,
                          child: Text(
                            tracker.isArchived
                                ? l10n.trackersMenuUnarchive
                                : l10n.trackersMenuArchive,
                          ),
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
        try {
          await TrackerWriter.updateTracker(
            id: tracker.id,
            title: tracker.title,
            isArchived: nextArchived,
            pinnedRank: nextArchived ? null : tracker.pinnedRank,
            setPinnedRank: nextArchived,
          );
          if (mounted) ref.read(appRefreshProvider.notifier).bump();
        } on TrackerLimitReached {
          if (!context.mounted) return;
          await showPaywall(
            context,
            contextLabel: AppLocalizations.of(context)!.paywallLabelTrackers,
          );
        } catch (_) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.genericError)),
          );
        }
    }
  }

  List<Tracker> _pinned(List<Tracker> all) {
    final items = all
        .where((t) => t.pinnedRank != null && !t.isArchived)
        .toList();
    items.sort((a, b) => a.pinnedRank!.compareTo(b.pinnedRank!));
    return items;
  }

  Future<void> _pinTracker(BuildContext context, Tracker tracker) async {
    final all = ref.read(allTrackersProvider);
    final pinned = _pinned(all);
    if (pinned.length >= 6) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.trackersMaxPinned),
          ),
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
    final pinned =
        all.where((t) => t.pinnedRank != null && t.id != tracker.id).toList()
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
      final activeCount = ref
          .read(allTrackersProvider)
          .where((t) => !t.isArchived)
          .length;
      if (activeCount >= TrackerWriter.freeActiveLimit &&
          !ref
              .read(premiumServiceProvider)
              .hasAccess(PremiumFeature.unlimitedTrackers)) {
        await showPaywall(
          context,
          contextLabel: AppLocalizations.of(context)!.paywallLabelTrackers,
        );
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
        final l10n = AppLocalizations.of(context)!;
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
                    tracker == null
                        ? l10n.trackersSheetNewTitle
                        : l10n.trackersSheetEditTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('tracker_title_input'),
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: l10n.trackersFieldTitle,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<TrackerValueType>(
                    initialValue: valueType,
                    items: TrackerValueType.values
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(_typeLabel(l10n, t, '')),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => valueType = value);
                    },
                    decoration: InputDecoration(
                      labelText: l10n.trackersFieldValueType,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('tracker_unit_input'),
                    controller: unitController,
                    decoration: InputDecoration(
                      labelText: l10n.trackersFieldUnit,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.trackersFieldEnableTarget),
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
                      decoration: InputDecoration(
                        labelText: l10n.trackersFieldTargetValue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<TargetDirection>(
                      initialValue: targetDirection,
                      items: [
                        DropdownMenuItem(
                          value: TargetDirection.atLeast,
                          child: Text(l10n.trackersDirectionAtLeast),
                        ),
                        DropdownMenuItem(
                          value: TargetDirection.atMost,
                          child: Text(l10n.trackersDirectionAtMost),
                        ),
                        DropdownMenuItem(
                          value: TargetDirection.exact,
                          child: Text(l10n.trackersDirectionExact),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => targetDirection = value);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: l10n.trackersFieldTargetDirection,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<TargetAggregation>(
                      initialValue: aggregation,
                      items: [
                        DropdownMenuItem(
                          value: TargetAggregation.sum,
                          child: Text(l10n.trackersAggregationSum),
                        ),
                        DropdownMenuItem(
                          value: TargetAggregation.avg,
                          child: Text(l10n.trackersAggregationAverage),
                        ),
                        DropdownMenuItem(
                          value: TargetAggregation.last,
                          child: Text(l10n.trackersAggregationLast),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => aggregation = value);
                      },
                      decoration: InputDecoration(
                        labelText: l10n.trackersFieldAggregation,
                      ),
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
                            decoration: InputDecoration(
                              labelText: l10n.trackersFieldScaleMin,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            key: const Key('tracker_scale_max_input'),
                            controller: scaleMaxController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: l10n.trackersFieldScaleMax,
                            ),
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
                                Text(_iconLabel(l10n, i)),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => selectedIcon = value);
                    },
                    decoration: InputDecoration(
                      labelText: l10n.trackersFieldIcon,
                    ),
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
                                Text(_colorLabel(l10n, c)),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => selectedColor = value);
                    },
                    decoration: InputDecoration(
                      labelText: l10n.trackersFieldColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(l10n.trackersButtonCancel),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          key: const Key('tracker_save_button'),
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(l10n.trackersButtonSave),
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
          SnackBar(
            content: Text(AppLocalizations.of(context)!.trackersInvalidTarget),
          ),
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
      } on TrackerLimitReached {
        if (!context.mounted) return;
        await showPaywall(
          context,
          contextLabel: AppLocalizations.of(context)!.paywallLabelTrackers,
        );
        return;
      } catch (e) {
        debugPrint('tracker create failed: $e');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.genericError)),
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

  String _typeLabel(AppLocalizations l10n, TrackerValueType type, String unit) {
    switch (type) {
      case TrackerValueType.boolean:
        return l10n.trackersTypeBoolean;
      case TrackerValueType.text:
        return l10n.trackersTypeText;
      case TrackerValueType.scale:
        return l10n.trackersTypeScale;
      case TrackerValueType.numeric:
      default:
        return unit.isEmpty
            ? l10n.trackersTypeNumeric
            : l10n.trackersTypeNumericWithUnit(unit);
    }
  }

  String _iconLabel(AppLocalizations l10n, _IconOption option) {
    switch (option.label) {
      case 'Fitness':
        return l10n.trackersIconFitness;
      case 'Food':
        return l10n.trackersIconFood;
      case 'Money':
        return l10n.trackersIconMoney;
      case 'Read':
        return l10n.trackersIconRead;
      case 'Mood':
        return l10n.trackersIconMood;
      case 'Water':
        return l10n.trackersIconWater;
      case 'Sleep':
        return l10n.trackersIconSleep;
      case 'Check':
        return l10n.trackersIconCheck;
      default:
        return option.label;
    }
  }

  String _colorLabel(AppLocalizations l10n, _ColorOption option) {
    switch (option.name) {
      case 'Default':
        return l10n.trackersColorDefault;
      case 'Blue':
        return l10n.trackersColorBlue;
      case 'Green':
        return l10n.trackersColorGreen;
      case 'Orange':
        return l10n.trackersColorOrange;
      case 'Purple':
        return l10n.trackersColorPurple;
      case 'Pink':
        return l10n.trackersColorPink;
      default:
        return option.name;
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
