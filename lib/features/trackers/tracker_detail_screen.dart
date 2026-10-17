// ignore_for_file: unreachable_switch_default
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/utils/icon_resolver.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class TrackerDetailScreen extends ConsumerWidget {
  const TrackerDetailScreen({super.key, required this.trackerId});

  final String trackerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final tracker = ref.watch(trackerByIdProvider(trackerId));
    final allEntries = ref.watch(trackerEntriesProvider);
    final entries =
        allEntries
            .where((e) => e.trackerId == trackerId && !e.isDeleted)
            .toList()
          ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

    if (tracker == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.trackerDetailTitle),
          leading: Navigator.of(context).canPop()
              ? BackButton(onPressed: () => Navigator.of(context).maybePop())
              : null,
        ),
        body: Center(child: Text(l10n.trackerDetailNotFound)),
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
            tooltip: l10n.trackerDetailAddEntryTooltip,
            key: const Key('tracker_add_entry'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _trackerHeader(l10n, tracker),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            Text(
              l10n.trackerDetailEmptyEntries,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          else
            ...entries.map((entry) => _entryTile(context, ref, tracker, entry)),
        ],
      ),
    );
  }

  Widget _trackerHeader(AppLocalizations l10n, Tracker tracker) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _parseColor(tracker.colorHex),
          child: Icon(
            iconFromCodePoint(tracker.iconCodePoint),
            color: LifePalette.contrastingInk(_parseColor(tracker.colorHex)),
            size: 18,
          ),
        ),
        title: Text(tracker.title),
        subtitle: Text(_typeLabel(l10n, tracker.valueType, tracker.unit)),
      ),
    );
  }

  Widget _entryTile(
    BuildContext context,
    WidgetRef ref,
    Tracker tracker,
    TrackerEntry entry,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final valueLabel = _formatValue(l10n, tracker, entry);
    return Card(
      child: ListTile(
        title: Text(valueLabel),
        subtitle: Text(_formatDateTime(entry.occurredAt)),
        trailing: PopupMenuButton<_EntryAction>(
          onSelected: (action) =>
              _handleEntryAction(context, ref, tracker, entry, action),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: _EntryAction.edit,
              child: Text(l10n.trackerDetailMenuEdit),
            ),
            PopupMenuItem(
              value: _EntryAction.delete,
              child: Text(l10n.trackerDetailMenuDelete),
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
        final l10n = AppLocalizations.of(context)!;
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.trackerDetailDeleteDialogTitle),
            content: Text(l10n.trackerDetailDeleteDialogBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.trackerDetailButtonCancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.trackerDetailButtonDelete),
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
    String? valueError;
    String? saveError;
    var saving = false;

    Future<void> saveEntry() async {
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
          meta: entry.meta,
          createdAtEpochMs: entry.createdAtEpochMs,
        );
      }
    }

    await showModalBottomSheet<bool>(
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
                    entry == null
                        ? l10n.trackerDetailEntrySheetNewTitle
                        : l10n.trackerDetailEntrySheetEditTitle,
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
                            lastDate: DateTime.now().add(
                              const Duration(days: 1),
                            ),
                          );
                          if (picked != null) {
                            setState(() => selectedDate = picked);
                          }
                        },
                        child: Text(l10n.trackerDetailPickDate),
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
                        child: Text(l10n.trackerDetailPickTime),
                      ),
                    ],
                  ),
                  if (isBoolean)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.trackerDetailEntryDone),
                      value: boolValue,
                      onChanged: (v) => setState(() => boolValue = v),
                    )
                  else if (isScale)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.trackerDetailEntryValueWithUnit(tracker.unit),
                        ),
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
                      onChanged: (_) {
                        if (valueError != null) {
                          setState(() => valueError = null);
                        }
                      },
                      decoration: InputDecoration(
                        errorText: valueError,
                        labelText: isText
                            ? l10n.trackerDetailEntryFieldText
                            : (tracker.unit.isEmpty
                                  ? l10n.trackerDetailEntryFieldValue
                                  : l10n.trackerDetailEntryFieldValueWithUnit(
                                      tracker.unit,
                                    )),
                      ),
                    ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const Key('entry_note_input'),
                    controller: noteController,
                    decoration: InputDecoration(
                      labelText: l10n.trackerDetailEntryFieldNote,
                    ),
                  ),
                  if (saveError != null)
                    Text(
                      saveError!,
                      key: const Key('entry_save_error'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(l10n.trackerDetailButtonCancel),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          key: const Key('entry_save_button'),
                          onPressed: saving
                              ? null
                              : () async {
                                  if (saving) return;
                                  if (!isBoolean &&
                                      !isText &&
                                      !isScale &&
                                      _parseNumber(valueController.text) ==
                                          null) {
                                    setState(
                                      () => valueError =
                                          l10n.quickAddInvalidNumber,
                                    );
                                    return;
                                  }
                                  setState(() {
                                    saving = true;
                                    saveError = null;
                                  });
                                  try {
                                    await saveEntry();
                                  } catch (_) {
                                    if (context.mounted) {
                                      setState(() {
                                        saving = false;
                                        saveError = l10n.categoriesActionFailed;
                                      });
                                    }
                                    return;
                                  }
                                  if (!context.mounted) return;
                                  ref.read(appRefreshProvider.notifier).bump();
                                  Navigator.pop(context, true);
                                },
                          child: Text(l10n.trackerDetailButtonSave),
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
  }

  String _formatValue(
    AppLocalizations l10n,
    Tracker tracker,
    TrackerEntry entry,
  ) {
    switch (tracker.valueType) {
      case TrackerValueType.boolean:
        // Older quick-add records stored booleans as numeric 1/0.
        return (entry.valueBool ?? (entry.value > 0))
            ? l10n.trackerDetailValueDone
            : l10n.trackerDetailValueNotDone;
      case TrackerValueType.text:
        return entry.valueText?.isNotEmpty == true
            ? entry.valueText!
            : l10n.trackerDetailValueText;
      case TrackerValueType.scale:
      case TrackerValueType.numeric:
      default:
        final value = entry.valueNum ?? entry.value;
        return '${value.toStringAsFixed(2)}${tracker.unit.isEmpty ? '' : ' ${tracker.unit}'}';
    }
  }

  String _typeLabel(AppLocalizations l10n, TrackerValueType type, String unit) {
    switch (type) {
      case TrackerValueType.boolean:
        return l10n.trackerDetailTypeBoolean;
      case TrackerValueType.text:
        return l10n.trackerDetailTypeText;
      case TrackerValueType.scale:
        return l10n.trackerDetailTypeScale;
      case TrackerValueType.numeric:
      default:
        return unit.isEmpty
            ? l10n.trackerDetailTypeNumeric
            : l10n.trackerDetailTypeNumericWithUnit(unit);
    }
  }

  double? _parseNumber(String input) {
    final normalized = input.trim().replaceAll(',', '.');
    final value = double.tryParse(normalized);
    return value != null && value.isFinite ? value : null;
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
