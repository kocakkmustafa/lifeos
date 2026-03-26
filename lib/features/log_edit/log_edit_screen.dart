import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/utils/date_keys.dart';
import 'package:lifeos/core/domain/category_models.dart';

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Log'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: _EditForm(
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
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Daily Check-in',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(title, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            labelText: 'Search categories',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        ...filtered.map((category) {
          if (category.valueType == CategoryValueType.numeric ||
              category.valueType == CategoryValueType.scale) {
            final list = widget.entriesByCategory[category.id] ?? const [];
            final value = list.isEmpty ? 0.0 : list.last.value;
            return Card(
              key: ValueKey(category.id),
              child: ListTile(
                title: Text(category.title),
                subtitle: Text(list.isEmpty
                    ? 'No value yet'
                    : '$value ${category.unit} • ${list.length} entries'),
                trailing: const Icon(Icons.add),
                onTap: () => category.valueType == CategoryValueType.scale
                    ? _openScaleDialog(category, value)
                    : _openNumericDialog(category, value),
              ),
            );
          }
          if (category.valueType == CategoryValueType.text) {
            final list = widget.entriesByCategory[category.id] ?? const [];
            return Card(
              key: ValueKey(category.id),
              child: ListTile(
                title: Text(category.title),
                subtitle: Text(
                    list.isEmpty ? 'No entries yet' : '${list.length} entries'),
                trailing: const Icon(Icons.add),
                onTap: () => _openTextDialog(category),
              ),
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
        FilledButton(
          onPressed: () async {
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
            }
            widget.onSave();
          },
          child: const Text('Save'),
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
    return Card(
      key: key,
      child: SwitchListTile(
        title: Text(title),
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Future<void> _openNumericDialog(
      Category category, double currentValue) async {
    final controller = TextEditingController(
        text: currentValue == 0 ? '' : currentValue.toString());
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
          decoration: InputDecoration(labelText: 'Value (${category.unit})'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final value = _parseNumber(controller.text);
    await CategoryEntryWriter.addEntry(
      categoryId: category.id,
      date: dateFromKey(widget.dateKey),
      value: value,
      source: 'manual',
    );
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> _openScaleDialog(Category category, double currentValue) async {
    double scaleValue =
        currentValue == 0 ? (category.scaleMin ?? 0) : currentValue;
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
                onChanged: (v) => setState(() => scaleValue = v),
              ),
              Text('Value: ${scaleValue.toStringAsFixed(1)} ${category.unit}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != true) return;
    await TrackerEntryWriter.addEntry(
      trackerId: category.id,
      occurredAt: dateFromKey(widget.dateKey),
      valueNum: scaleValue,
      note: null,
      meta: const {'source': 'manual'},
    );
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
          decoration: const InputDecoration(labelText: 'Text'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != true) return;
    await TrackerEntryWriter.addEntry(
      trackerId: category.id,
      occurredAt: dateFromKey(widget.dateKey),
      valueText: controller.text.trim(),
      note: null,
      meta: const {'source': 'manual'},
    );
    ref.read(appRefreshProvider.notifier).bump();
  }

  double _parseNumber(String input) {
    final normalized = input.trim().replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0.0;
  }
}

String _two(int v) => v.toString().padLeft(2, '0');
