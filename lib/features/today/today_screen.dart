import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/domain/category_models.dart';
import '../../core/services/app_refresh.dart';
import '../../core/services/category_providers.dart';
import '../../core/storage/hive_service.dart';
import '../../core/utils/date_keys.dart';
import '../dashboard/presentation/dashboard_metrics_provider.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  final _searchController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _searchController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _syncNote();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final selectedKey = dateKeyFromDate(_selectedDate);
    final entries = ref.watch(categoryEntriesByDateProvider(selectedKey));
    final metrics = ref.watch(dashboardMetricsProvider);

    final query = _searchController.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? categories
        : categories
            .where((c) => c.title.toLowerCase().contains(query))
            .toList();

    final entriesByCategory = <String, List<CategoryEntry>>{};
    for (final entry in entries) {
      entriesByCategory.putIfAbsent(entry.categoryId, () => []).add(entry);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
        actions: [
          IconButton(
            tooltip: 'Edit past date',
            onPressed: () => _openDateEditor(context),
            icon: const Icon(Icons.calendar_today),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Daily Check-in (${dateKeyFromDate(_selectedDate)})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Selected date: ${dateKeyFromDate(_selectedDate)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              TextButton(
                onPressed: () => _pickDate(context),
                child: const Text('Pick date'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Search categories',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text('Workout streak: ${metrics.gymStreak}d')),
              Chip(label: Text('Diet streak: ${metrics.dietStreak}d')),
              Chip(label: Text('Finance streak: ${metrics.financeStreak}d')),
            ],
          ),
          const SizedBox(height: 16),
          ...filtered.map((category) {
            final list = entriesByCategory[category.id] ?? const [];
            final value = list.isEmpty ? 0.0 : list.last.value;
            if (category.valueType == CategoryValueType.numeric ||
                category.valueType == CategoryValueType.scale) {
              return Card(
                key: ValueKey(category.id),
                child: ListTile(
                  title: Text(category.title),
                  subtitle: Text(
                    list.isEmpty
                        ? 'No value yet'
                        : '$value ${category.unit} • ${list.length} entries',
                  ),
                  trailing: const Icon(Icons.add),
                  onTap: () => category.valueType == CategoryValueType.scale
                      ? _openScaleDialog(context, category, value)
                      : _openNumericDialog(context, category, value),
                ),
              );
            }
            if (category.valueType == CategoryValueType.text) {
              return Card(
                key: ValueKey(category.id),
                child: ListTile(
                  title: Text(category.title),
                  subtitle: Text(
                    list.isEmpty ? 'No entries yet' : '${list.length} entries',
                  ),
                  trailing: const Icon(Icons.add),
                  onTap: () => _openTextDialog(context, category),
                ),
              );
            }
            return _toggle(
              key: ValueKey(category.id),
              title: category.title,
              value: list.isNotEmpty,
              onChanged: (v) async {
                if (v) {
                  await CategoryEntryWriter.addEntry(
                    categoryId: category.id,
                    date: _selectedDate,
                    value: 1.0,
                    source: 'manual',
                  );
                } else {
                  await CategoryEntryWriter.deleteEntry(
                    categoryId: category.id,
                    dateKey: selectedKey,
                  );
                }
                ref.read(appRefreshProvider.notifier).bump();
              },
            );
          }),
          const SizedBox(height: 20),
          _sectionTitle('Gün Sonu Özeti'),
          const SizedBox(height: 8),
          _entrySummaryList(entriesByCategory, categories),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Bugün neler yaptım?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: () async {
                await HiveService.writeDailyNote(
                  dateKeyFromDate(_selectedDate),
                  _noteController.text.trim(),
                );
                ref.read(appRefreshProvider.notifier).bump();
              },
              child: const Text('Save'),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Saved automatically ✅',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Future<void> _openDateEditor(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 365 * 5)),
      lastDate: now,
    );

    if (picked == null || !context.mounted) return;
    final key = dateKeyFromDate(picked);
    context.push('/log/edit?date=$key');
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
    BuildContext context,
    Category category,
    double currentValue,
  ) async {
    final controller =
        TextEditingController(text: currentValue == 0 ? '' : currentValue.toString());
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
      date: _selectedDate,
      value: value,
      source: 'manual',
    );
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> _openScaleDialog(
    BuildContext context,
    Category category,
    double currentValue,
  ) async {
    double scaleValue = currentValue == 0 ? (category.scaleMin ?? 0) : currentValue;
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
      occurredAt: _selectedDate,
      valueNum: scaleValue,
      note: null,
      meta: const {'source': 'manual'},
    );
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> _openTextDialog(
    BuildContext context,
    Category category,
  ) async {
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
      occurredAt: _selectedDate,
      valueText: controller.text.trim(),
      note: null,
      meta: const {'source': 'manual'},
    );
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() => _selectedDate = picked);
    _syncNote();
  }

  void _syncNote() {
    final key = dateKeyFromDate(_selectedDate);
    final note = HiveService.readDailyNote(key);
    _noteController.text = note ?? '';
  }

  double _parseNumber(String input) {
    final normalized = input.trim().replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0.0;
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
    );
  }

  Widget _entrySummaryList(
    Map<String, List<CategoryEntry>> entriesByCategory,
    List<Category> categories,
  ) {
    final items = <Widget>[];
    for (final category in categories) {
      final list = entriesByCategory[category.id] ?? const [];
      if (list.isEmpty) continue;
      double total = 0.0;
      if (category.valueType == CategoryValueType.boolean) {
        total = list.where((e) => e.valueBool == true || e.value > 0).length.toDouble();
      } else if (category.valueType == CategoryValueType.text) {
        total = list.where((e) => (e.valueText ?? '').isNotEmpty).length.toDouble();
      } else {
        for (final e in list) {
          total += e.valueNum ?? e.value;
        }
      }
      final valueText = category.valueType == CategoryValueType.boolean ||
              category.valueType == CategoryValueType.text
          ? '${total.toInt()} entries'
          : '${total.toStringAsFixed(2)} ${category.unit} • ${list.length} entries';
      items.add(Card(
        child: ListTile(
          title: Text(category.title),
          subtitle: Text(valueText),
        ),
      ));
    }

    if (items.isEmpty) {
      return const Text('No entries for this day.');
    }
    return Column(children: items);
  }
}
