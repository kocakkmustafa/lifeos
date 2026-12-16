import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/storage/write_failure.dart';
import 'package:lifeos/core/utils/date_keys.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

class LogEditScreen extends ConsumerWidget {
  const LogEditScreen({super.key, required this.dateKey});

  final String dateKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final entries = ref.watch(categoryEntriesByDateProvider(dateKey));
    final entriesByCategory = <String, List<CategoryEntry>>{};
    for (final entry in entries) {
      entriesByCategory.putIfAbsent(entry.categoryId, () => []).add(entry);
    }

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.logEditTopBarLabel,
      ),
      child: _EditForm(
        key: ValueKey(dateKey),
        dateKey: dateKey,
        categories: categories,
        entriesByCategory: entriesByCategory,
        onSave: () {
          ref.read(appRefreshProvider.notifier).bump();
          if (context.mounted) context.pop();
        },
      ),
    );
  }
}

class _EditForm extends ConsumerStatefulWidget {
  const _EditForm({
    super.key,
    required this.dateKey,
    required this.categories,
    required this.entriesByCategory,
    required this.onSave,
  });

  final String dateKey;
  final List<Category> categories;
  final Map<String, List<CategoryEntry>> entriesByCategory;
  final VoidCallback onSave;

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  late Map<String, bool> _values;
  final _searchController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _values = {
      for (final category in widget.categories)
        category.id:
            (widget.entriesByCategory[category.id]?.isNotEmpty ?? false),
    };
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _EditForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categories != widget.categories ||
        oldWidget.entriesByCategory != widget.entriesByCategory) {
      _values = {
        for (final category in widget.categories)
          category.id:
              (widget.entriesByCategory[category.id]?.isNotEmpty ?? false),
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = dateFromKey(widget.dateKey);
    final title = '${_two(date.year)}-${_two(date.month)}-${_two(date.day)}';
    final query = _searchController.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? widget.categories
        : widget.categories
              .where((c) => c.title.toLowerCase().contains(query))
              .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Text(
          AppLocalizations.of(context)!.logEditTitle,
          style: LifeType.h1(context).copyWith(fontSize: 24),
        ),
        const SizedBox(height: 6),
        Text(title, style: LifeType.caption(context)),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          style: LifeType.body(context),
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.logEditSearchHint,
            hintStyle: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).inkTertiary),
            prefixIcon: Icon(
              Icons.search,
              color: LifePalette.of(context).inkTertiary,
              size: 18,
            ),
            filled: true,
            fillColor: LifePalette.of(context).bgInset,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: LifePalette.of(context).line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: LifePalette.of(context).line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: LifePalette.of(context).accent,
                width: 1.5,
              ),
            ),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        ...filtered.map((category) {
          if (category.valueType == CategoryValueType.numeric ||
              category.valueType == CategoryValueType.scale) {
            final list = widget.entriesByCategory[category.id] ?? const [];
            final value = list.isEmpty ? 0.0 : list.last.value;
            return _tileCard(
              key: ValueKey(category.id),
              title: category.title,
              subtitle: list.isEmpty
                  ? AppLocalizations.of(context)!.logEditNoValueYet
                  : AppLocalizations.of(context)!.logEditValueUnitRecords(
                      value,
                      category.unit,
                      list.length,
                    ),
              onTap: () => category.valueType == CategoryValueType.scale
                  ? _openScaleDialog(category, value)
                  : _openNumericDialog(category, value),
            );
          }
          if (category.valueType == CategoryValueType.text) {
            final list = widget.entriesByCategory[category.id] ?? const [];
            return _tileCard(
              key: ValueKey(category.id),
              title: category.title,
              subtitle: list.isEmpty
                  ? AppLocalizations.of(context)!.logEditNoRecordsYet
                  : AppLocalizations.of(
                      context,
                    )!.logEditRecordsCount(list.length),
              onTap: () => _openTextDialog(category),
            );
          }
          return _toggle(
            key: ValueKey(category.id),
            title: category.title,
            value: _values[category.id] ?? false,
            onChanged: (v) => setState(() => _values[category.id] = v),
          );
        }),
        const SizedBox(height: 20),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: LifePalette.of(context).accent,
            foregroundColor: LifePalette.of(context).bgPrimary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () async {
            if (_saving) return;
            _saving = true;
            var wrote = false;
            final bool ok;
            try {
              ok = await _tryWrite(
                () async {
                  for (final category in widget.categories) {
                    if (category.valueType == CategoryValueType.numeric ||
                        category.valueType == CategoryValueType.scale ||
                        category.valueType == CategoryValueType.text) {
                      continue;
                    }
                    final value = _values[category.id] ?? false;
                    if (value) {
                      await CategoryEntryWriter.addEntry(
                        categoryId: category.id,
                        date: date,
                        value: 1.0,
                        source: 'manual',
                      );
                    } else {
                      await CategoryEntryWriter.deleteEntry(
                        categoryId: category.id,
                        dateKey: widget.dateKey,
                      );
                    }
                    wrote = true;
                  }
                },
                onFail: () {
                  if (wrote) ref.read(appRefreshProvider.notifier).bump();
                },
              );
            } finally {
              _saving = false;
            }
            if (ok) widget.onSave();
          },
          child: Text(AppLocalizations.of(context)!.logEditSaveButton),
        ),
      ],
    );
  }

  Widget _toggle({
    Key? key,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: SwitchListTile(
        title: Text(
          title,
          style: LifeType.body(
            context,
          ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        value: value,
        activeThumbColor: LifePalette.of(context).accent,
        onChanged: onChanged,
      ),
    );
  }

  Widget _tileCard({
    required Key key,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: ListTile(
        title: Text(
          title,
          style: LifeType.body(
            context,
          ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(subtitle, style: LifeType.caption(context)),
        trailing: Icon(
          Icons.add,
          color: LifePalette.of(context).inkTertiary,
          size: 18,
        ),
        onTap: onTap,
      ),
    );
  }

  /// Yazımı dener; hata atarsa (kapı StateError dahil) yutmaz: kullanıcıya
  /// genel hata gösterir ve false döner (çağıran başarı yoluna gitmez).
  /// İstisna ayrıntısı gösterilmez/loglanmaz; yalnız tür adı.
  ///
  /// Yalnız `StateError`, `Exception` ve `HiveError` yakalanır
  /// ([isUserVisibleWriteFailure]); diğer `Error`'lar (TypeError
  /// vb.) yeniden atılır (çökme raporlaması). [onFail] hata ekranından önce
  /// çalışır (kısmi başarıda yenileme için).
  Future<bool> _tryWrite(
    Future<void> Function() write, {
    VoidCallback? onFail,
  }) async {
    try {
      await write();
      return true;
    } catch (e) {
      if (!isUserVisibleWriteFailure(e)) rethrow;
      debugPrint('log_edit: save failed (${e.runtimeType})');
      if (mounted) {
        onFail?.call();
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
      return false;
    }
  }

  Future<void> _openNumericDialog(
    Category category,
    double currentValue,
  ) async {
    final controller = TextEditingController(
      text: currentValue == 0 ? '' : currentValue.toString(),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(category.title),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(
            signed: true,
            decimal: true,
          ),
          decoration: InputDecoration(
            labelText: AppLocalizations.of(
              context,
            )!.categoriesValueWithUnit(category.unit),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.logEditCancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: LifePalette.of(context).accent,
              foregroundColor: LifePalette.of(context).bgPrimary,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.logEditSaveButton),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final value = _parseNumber(controller.text);
    final ok = await _tryWrite(
      () => CategoryEntryWriter.addEntry(
        categoryId: category.id,
        date: dateFromKey(widget.dateKey),
        value: value,
        source: 'manual',
      ),
    );
    if (!ok || !mounted) return;
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> _openScaleDialog(Category category, double currentValue) async {
    double scaleValue = currentValue == 0
        ? (category.scaleMin ?? 0)
        : currentValue;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(category.title),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Slider(
                value: scaleValue,
                min: category.scaleMin ?? 0,
                max: category.scaleMax ?? 10,
                divisions: 20,
                label: scaleValue.toStringAsFixed(1),
                activeColor: LifePalette.of(context).accent,
                onChanged: (v) => setState(() => scaleValue = v),
              ),
              Text(
                AppLocalizations.of(context)!.logEditValueLabel(
                  scaleValue.toStringAsFixed(1),
                  category.unit,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.logEditCancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: LifePalette.of(context).accent,
              foregroundColor: LifePalette.of(context).bgPrimary,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.logEditSaveButton),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final ok = await _tryWrite(
      () => TrackerEntryWriter.addEntry(
        trackerId: category.id,
        occurredAt: dateFromKey(widget.dateKey),
        valueNum: scaleValue,
        note: null,
        meta: const {'source': 'manual'},
      ),
    );
    if (!ok || !mounted) return;
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> _openTextDialog(Category category) async {
    final controller = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(category.title),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.text,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context)!.logEditTextLabel,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.logEditCancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: LifePalette.of(context).accent,
              foregroundColor: LifePalette.of(context).bgPrimary,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.logEditSaveButton),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final ok = await _tryWrite(
      () => TrackerEntryWriter.addEntry(
        trackerId: category.id,
        occurredAt: dateFromKey(widget.dateKey),
        valueText: controller.text.trim(),
        note: null,
        meta: const {'source': 'manual'},
      ),
    );
    if (!ok || !mounted) return;
    ref.read(appRefreshProvider.notifier).bump();
  }

  double _parseNumber(String input) {
    final normalized = input.trim().replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0.0;
  }
}

String _two(int v) => v.toString().padLeft(2, '0');
