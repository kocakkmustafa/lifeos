import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/quick_add/presentation/quick_add_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class QuickAddScreen extends ConsumerStatefulWidget {
  const QuickAddScreen({super.key});

  @override
  ConsumerState<QuickAddScreen> createState() => _QuickAddScreenState();
}

class _QuickAddScreenState extends ConsumerState<QuickAddScreen> {
  // v2 perf-P0: satır içi TextField'lar her rebuild'de (onChanged → provider
  // state değişimi → tüm ekran rebuild) satır içinde `TextEditingController(...)`
  // ile yeniden yaratılıyor, referans saklanmadığı için hiç dispose edilmiyordu
  // → her tuş vuruşunda sızan controller + imleç zıplaması. Anahtar (tracker id)
  // başına TEK controller tutup yeniden kullanıyoruz; dışarıdan gelen değer
  // (temizleme/undo) controller.text'ten farklıysa senkronize ediyoruz ama
  // kullanıcı yazarken (metin zaten eşitken) imleci ZIPLATMIYORUZ.
  final Map<String, TextEditingController> _valueControllers = {};
  final Map<String, TextEditingController> _noteControllers = {};

  DateTime _now() => ref.read(dayClockProvider)();

  /// The day above the form: the earliest one a row was begun on, else today.
  /// A filled row of another day says its own.
  DateTime _formDay(QuickAddState state) {
    final now = _now();
    var day = AppDay.dayOf(now);
    for (final row in state.rows.values) {
      final own = AppDay.dayOf(row.entryTime(now));
      if (own.isBefore(day)) day = own;
    }
    return day;
  }

  TextEditingController _controllerFor(
    Map<String, TextEditingController> pool,
    String id,
    String text,
  ) {
    final controller = pool.putIfAbsent(
      id,
      () =>
          TextEditingController(text: text)
            ..selection = TextSelection.collapsed(offset: text.length),
    );
    if (controller.text != text) {
      controller.text = text;
      controller.selection = TextSelection.collapsed(offset: text.length);
    }
    return controller;
  }

  @override
  void dispose() {
    for (final c in _valueControllers.values) {
      c.dispose();
    }
    for (final c in _noteControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pinned = ref.watch(pinnedTrackersProvider);
    final state = ref.watch(quickAddControllerProvider);
    final controller = ref.read(quickAddControllerProvider.notifier);
    ref.watch(appDayProvider);
    final formDay = _formDay(state);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.quickAddTitle),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            AppLocalizations.of(
              context,
            )!.quickAddDateLabel(_formatDate(formDay)),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          if (pinned.isEmpty)
            StateView.empty(
              title: AppLocalizations.of(context)!.quickAddEmptyTitle,
              message: AppLocalizations.of(context)!.quickAddEmptyMessage,
            )
          else ...[
            FilledButton.icon(
              onPressed: () async {
                final result = await controller.addAll(
                  trackers: pinned,
                  date: _now(),
                );
                if (!context.mounted) return;
                if (result.writeFailed) {
                  if (result.entryIds.isNotEmpty) {
                    ref.read(appRefreshProvider.notifier).bump();
                  }
                  _showWriteError(context);
                  return;
                }
                if (result.entryIds.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context)!.quickAddNothingToAdd,
                      ),
                    ),
                  );
                  return;
                }
                ref.read(appRefreshProvider.notifier).bump();
                _showUndo(
                  context,
                  ref,
                  result.entryIds,
                  AppLocalizations.of(
                    context,
                  )!.quickAddAddedEntries(result.entryIds.length),
                );
                if (result.hadInvalid) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context)!.quickAddInvalidNumber,
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.playlist_add),
              label: Text(AppLocalizations.of(context)!.quickAddAddAllFilled),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: pinned.length,
              itemBuilder: (context, index) {
                final tracker = pinned[index];
                final row = state.rows[tracker.id];
                return _row(context, ref, tracker, row, controller, formDay);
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
    DateTime formDay,
  ) {
    final ownDay = row != null && row.filled
        ? AppDay.dayOf(row.entryTime(_now()))
        : formDay;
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
                  tooltip: AppLocalizations.of(context)!.quickAddNoteTooltip,
                  icon: const Icon(Icons.sticky_note_2_outlined),
                  onPressed: () => controller.toggleNote(tracker.id),
                ),
              ],
            ),
            if (ownDay != formDay)
              Text(
                AppLocalizations.of(
                  context,
                )!.quickAddDateLabel(_formatDate(ownDay)),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            const SizedBox(height: 8),
            if (isBoolean)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(AppLocalizations.of(context)!.quickAddDone),
                value: boolValue,
                onChanged: (v) => controller.setBool(tracker.id, v),
              )
            else
              TextField(
                controller: _controllerFor(
                  _valueControllers,
                  tracker.id,
                  valueText,
                ),
                keyboardType: isText
                    ? TextInputType.text
                    : const TextInputType.numberWithOptions(
                        signed: true,
                        decimal: true,
                      ),
                decoration: InputDecoration(
                  labelText: isText
                      ? AppLocalizations.of(context)!.quickAddTextLabel
                      : AppLocalizations.of(context)!.quickAddValueLabel,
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
                controller: _controllerFor(
                  _noteControllers,
                  tracker.id,
                  noteText,
                ),
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.quickAddNoteLabel,
                ),
                onChanged: (v) => controller.updateNote(tracker.id, v),
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () async {
                  final result = await controller.addOne(
                    tracker: tracker,
                    date: row?.entryTime(_now()) ?? _now(),
                  );
                  if (!context.mounted) return;
                  if (result.writeFailed) {
                    _showWriteError(context);
                    return;
                  }
                  if (result.entryId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          result.error ??
                              AppLocalizations.of(
                                context,
                              )!.quickAddInvalidNumber,
                        ),
                      ),
                    );
                    return;
                  }
                  controller.clearRow(tracker.id);
                  ref.read(appRefreshProvider.notifier).bump();
                  _showUndo(
                    context,
                    ref,
                    [result.entryId!],
                    AppLocalizations.of(
                      context,
                    )!.quickAddAddedSingle(tracker.title),
                  );
                  _tryHaptic();
                },
                child: Text(AppLocalizations.of(context)!.quickAddAddButton),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showWriteError(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Semantics(
          liveRegion: true,
          child: Text(AppLocalizations.of(context)!.genericError),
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
          label: AppLocalizations.of(context)!.quickAddUndo,
          onPressed: () async {
            await ref.read(quickAddControllerProvider.notifier).undo(ids);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context)!.quickAddUndone),
                ),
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
