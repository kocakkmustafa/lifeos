// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';

class CategoryDetailScreen extends ConsumerStatefulWidget {
  const CategoryDetailScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  ConsumerState<CategoryDetailScreen> createState() =>
      _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends ConsumerState<CategoryDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _unitController;
  String? _loadedCategoryId;
  String _selectedColorHex = _colorOptions.first.hex;
  _IconOption _selectedIcon = _iconOptions.first;
  int _filterDays = 30;
  PlanCadence? _planFilter;
  bool _filterHasNotes = false;
  bool _filterRecent = false;
  CategoryValueType _selectedType = CategoryValueType.boolean;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _unitController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final category = ref.watch(categoryByIdProvider(widget.categoryId));
    final entries = ref
        .watch(categoryEntriesProvider)
        .where((e) => e.categoryId == widget.categoryId)
        .toList()
      ..sort((a, b) => b.occurredAt.millisecondsSinceEpoch
          .compareTo(a.occurredAt.millisecondsSinceEpoch));
    final plans = ref
        .watch(categoryPlansProvider)
        .where((p) => p.categoryId == widget.categoryId)
        .toList()
      ..sort((a, b) => b.updatedAtEpochMs.compareTo(a.updatedAtEpochMs));
    final builtInMap = ref.watch(builtInCategoryMapProvider);
    final isBuiltIn = builtInMap.values.contains(widget.categoryId);

    if (category == null) {
      return const Scaffold(
        body: Center(child: Text('Category not found')),
      );
    }

    if (_loadedCategoryId != category.id) {
      _loadedCategoryId = category.id;
      _titleController.text = category.title;
      _unitController.text = category.unit;
      _selectedColorHex = category.colorHex;
      _selectedIcon = _iconOptions.firstWhere(
        (i) => i.icon.codePoint == category.iconCodePoint,
        orElse: () => _iconOptions.first,
      );
      _selectedType = category.valueType;
      _isActive = category.isActive;
      if (!_colorOptions.any((c) => c.hex == _selectedColorHex)) {
        _selectedColorHex = _colorOptions.first.hex;
      }
    }

    final filteredEntries = _filterDays <= 0
        ? entries
        : entries.where((e) {
            final cutoff = DateTime.now().subtract(Duration(days: _filterDays));
            return e.dateEpochMs >=
                DateTime(cutoff.year, cutoff.month, cutoff.day)
                    .millisecondsSinceEpoch;
          }).toList();

    double totalValue = 0.0;
    if (category.valueType == CategoryValueType.boolean) {
      totalValue = filteredEntries
          .where((e) => e.valueBool == true || e.value > 0)
          .length
          .toDouble();
    } else if (category.valueType == CategoryValueType.text) {
      totalValue = filteredEntries
          .where((e) => (e.valueText ?? '').isNotEmpty)
          .length
          .toDouble();
    } else {
      totalValue = filteredEntries.fold<double>(
        0.0,
        (sum, e) => sum + (e.valueNum ?? e.value),
      );
    }
    final avgValue =
        filteredEntries.isEmpty ? 0.0 : totalValue / filteredEntries.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(category.title),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
        actions: [
          IconButton(
            tooltip: 'Add entry',
            icon: const Icon(Icons.add),
            onPressed: () => _openEntryDialog(context, category),
          ),
          if (!isBuiltIn)
            IconButton(
              tooltip: 'Delete category',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(context, category),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle('Details'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _unitController,
                    decoration: const InputDecoration(labelText: 'Unit'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<CategoryValueType>(
                    initialValue: _selectedType,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(
                        value: CategoryValueType.boolean,
                        child: Text('Boolean (did / not)'),
                      ),
                      DropdownMenuItem(
                        value: CategoryValueType.numeric,
                        child: Text('Numeric (kg, min, ₺, count)'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _selectedType = value);
                    },
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active'),
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedColorHex,
                    decoration: const InputDecoration(labelText: 'Color'),
                    items: _colorOptions
                        .map((c) => DropdownMenuItem(
                              value: c.hex,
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
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _selectedColorHex = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<_IconOption>(
                    initialValue: _selectedIcon,
                    decoration: const InputDecoration(labelText: 'Icon'),
                    items: _iconOptions
                        .map((i) => DropdownMenuItem(
                              value: i,
                              child: Row(
                                children: [
                                  Icon(i.icon),
                                  const SizedBox(width: 8),
                                  Text(i.label),
                                ],
                              ),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _selectedIcon = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      onPressed: () async {
                        await CategoryWriter.updateCategory(
                          id: category.id,
                          title: _titleController.text,
                          unit: _selectedType == CategoryValueType.boolean
                              ? 'count'
                              : _unitController.text,
                          colorHex: _selectedColorHex,
                          iconCodePoint: _selectedIcon.icon.codePoint,
                          iconFontFamily: 'MaterialIcons',
                          valueType: _selectedType,
                          isActive: _isActive,
                        );
                        ref.read(appRefreshProvider.notifier).bump();
                      },
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Entries'),
          const SizedBox(height: 8),
          _filterChips(),
          const SizedBox(height: 8),
          _summaryRow(totalValue, avgValue, filteredEntries.length, category),
          const SizedBox(height: 8),
          if (filteredEntries.isEmpty)
            const Text('No entries yet.')
          else
            ...filteredEntries
                .map((entry) => _entryTile(context, category, entry)),
          const SizedBox(height: 20),
          _sectionTitle('Plans'),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: () => _openPlanDialog(context, category),
              icon: const Icon(Icons.add),
              label: const Text('Add plan'),
            ),
          ),
          const SizedBox(height: 8),
          _planFilterChips(),
          const SizedBox(height: 8),
          if (_filteredPlans(plans).isEmpty)
            const Text('No plans yet.')
          else
            ..._filteredPlans(plans)
                .map((plan) => _planTile(context, category, plan)),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800));
  }

  Widget _entryTile(
      BuildContext context, Category category, CategoryEntry entry) {
    String valueLabel;
    switch (category.valueType) {
      case CategoryValueType.boolean:
        valueLabel = entry.valueBool == true ? 'Yes' : 'No';
        break;
      case CategoryValueType.text:
        valueLabel = entry.valueText ?? '';
        break;
      case CategoryValueType.scale:
      case CategoryValueType.numeric:
        final numValue = entry.valueNum ?? entry.value;
        valueLabel = '$numValue ${category.unit}'.trim();
        break;
    }
    final subtitle = [
      if (entry.note != null && entry.note!.trim().isNotEmpty)
        entry.note!.trim(),
      if (entry.source != null && entry.source!.trim().isNotEmpty)
        'Source: ${entry.source!.trim()}',
    ].join(' • ');

    return Card(
      child: ListTile(
        title: Text('${entry.dateKey} • $valueLabel'),
        subtitle: subtitle.isEmpty ? null : Text(subtitle),
        trailing: const Icon(Icons.edit),
        onTap: () => _openEntryDialog(context, category, entry: entry),
      ),
    );
  }

  Widget _planTile(BuildContext context, Category category, CategoryPlan plan) {
    return Card(
      child: ListTile(
        title: Text(plan.title),
        subtitle: Text('${_cadenceLabel(plan.cadence)} • ${plan.body ?? '—'}'),
        trailing: const Icon(Icons.edit),
        onTap: () => _openPlanDialog(context, category, plan: plan),
        onLongPress: () => _confirmDeletePlan(context, plan),
      ),
    );
  }

  Widget _planFilterChips() {
    return Wrap(
      spacing: 8,
      children: [
        _chip('All', _planFilter == null,
            () => setState(() => _planFilter = null)),
        _chip('Daily', _planFilter == PlanCadence.daily,
            () => setState(() => _planFilter = PlanCadence.daily)),
        _chip('Weekly', _planFilter == PlanCadence.weekly,
            () => setState(() => _planFilter = PlanCadence.weekly)),
        _chip('Monthly', _planFilter == PlanCadence.monthly,
            () => setState(() => _planFilter = PlanCadence.monthly)),
        _chip('Yearly', _planFilter == PlanCadence.yearly,
            () => setState(() => _planFilter = PlanCadence.yearly)),
        _chip('Has notes', _filterHasNotes,
            () => setState(() => _filterHasNotes = !_filterHasNotes)),
        _chip('Recent', _filterRecent,
            () => setState(() => _filterRecent = !_filterRecent)),
      ],
    );
  }

  List<CategoryPlan> _filteredPlans(List<CategoryPlan> plans) {
    var filtered = plans;
    if (_planFilter != null) {
      filtered = filtered.where((p) => p.cadence == _planFilter).toList();
    }
    if (_filterHasNotes) {
      filtered =
          filtered.where((p) => (p.body ?? '').trim().isNotEmpty).toList();
    }
    if (_filterRecent) {
      final cutoff = DateTime.now().subtract(const Duration(days: 7));
      final cutoffMs = DateTime(cutoff.year, cutoff.month, cutoff.day)
          .millisecondsSinceEpoch;
      filtered = filtered.where((p) => p.updatedAtEpochMs >= cutoffMs).toList();
    }
    return filtered;
  }

  Widget _filterChips() {
    return Wrap(
      spacing: 8,
      children: [
        _chip('All', _filterDays <= 0, () => setState(() => _filterDays = 0)),
        _chip('7d', _filterDays == 7, () => setState(() => _filterDays = 7)),
        _chip('30d', _filterDays == 30, () => setState(() => _filterDays = 30)),
        _chip('90d', _filterDays == 90, () => setState(() => _filterDays = 90)),
      ],
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }

  Widget _summaryRow(double total, double avg, int count, Category category) {
    return Row(
      children: [
        Expanded(
          child: _summaryCard('Entries', '$count'),
        ),
        const SizedBox(width: 8),
        Expanded(
          child:
              _summaryCard('Total', '${_formatValue(total)} ${category.unit}'),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryCard('Avg', '${_formatValue(avg)} ${category.unit}'),
        ),
      ],
    );
  }

  Widget _summaryCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xFF8A887F).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Future<void> _openEntryDialog(
    BuildContext context,
    Category category, {
    CategoryEntry? entry,
  }) async {
    final isBoolean = category.valueType == CategoryValueType.boolean;
    final isText = category.valueType == CategoryValueType.text;
    final isScale = category.valueType == CategoryValueType.scale;
    final valueController = TextEditingController(
      text: entry == null
          ? ''
          : (isText
              ? (entry.valueText ?? '')
              : (entry.valueNum ?? entry.value).toString()),
    );
    final noteController = TextEditingController(text: entry?.note ?? '');
    final sourceController = TextEditingController(text: entry?.source ?? '');
    DateTime selectedDate = entry == null ? DateTime.now() : entry.occurredAt;
    bool boolValue = entry?.valueBool ?? ((entry?.value ?? 0) > 0);
    double scaleValue = entry?.valueNum ?? category.scaleMin ?? 0.0;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(entry == null ? 'New Entry' : 'Edit Entry'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(_formatDate(selectedDate))),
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
                        Text('Value (${category.unit})'),
                        Slider(
                          value: scaleValue,
                          min: category.scaleMin ?? 0,
                          max: category.scaleMax ?? 10,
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
                        labelText: isText ? 'Text' : 'Value (${category.unit})',
                      ),
                    ),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(labelText: 'Note'),
                  ),
                  TextField(
                    controller: sourceController,
                    decoration: const InputDecoration(labelText: 'Source'),
                  ),
                ],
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
            );
          },
        );
      },
    );

    if (saved != true) return;
    final valueNum = isBoolean
        ? null
        : (isScale ? scaleValue : _parseNumber(valueController.text));
    final valueBool = isBoolean ? boolValue : null;
    final valueText = isText ? valueController.text.trim() : null;
    final note =
        noteController.text.trim().isEmpty ? null : noteController.text.trim();
    final source = sourceController.text.trim().isEmpty
        ? null
        : sourceController.text.trim();
    if (entry == null) {
      await TrackerEntryWriter.addEntry(
        trackerId: category.id,
        occurredAt: selectedDate,
        valueNum: valueNum,
        valueBool: valueBool,
        valueText: valueText,
        note: note,
        meta: source == null ? null : {'source': source},
      );
    } else {
      await TrackerEntryWriter.updateEntry(
        id: entry.id,
        trackerId: category.id,
        occurredAt: selectedDate,
        valueNum: valueNum,
        valueBool: valueBool,
        valueText: valueText,
        note: note,
        meta: source == null ? null : {'source': source},
        createdAtEpochMs: entry.createdAtEpochMs,
      );
    }
    ref.read(appRefreshProvider.notifier).bump();
  }

  double _parseNumber(String input) {
    final normalized = input.trim().replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0.0;
  }

  Future<void> _confirmDelete(BuildContext context, Category category) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete category?'),
        content: const Text('All entries under this category will be removed.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await CategoryWriter.deleteCategory(category.id);
    ref.read(appRefreshProvider.notifier).bump();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _openPlanDialog(
    BuildContext context,
    Category category, {
    CategoryPlan? plan,
  }) async {
    final titleController = TextEditingController(text: plan?.title ?? '');
    final bodyController = TextEditingController(text: plan?.body ?? '');
    PlanCadence cadence = plan?.cadence ?? PlanCadence.weekly;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: Text(plan == null ? 'New Plan' : 'Edit Plan'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<PlanCadence>(
                  initialValue: cadence,
                  decoration: const InputDecoration(labelText: 'Cadence'),
                  items: PlanCadence.values
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(_cadenceLabel(c)),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => cadence = value);
                  },
                ),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                TextField(
                  controller: bodyController,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'Details (optional)'),
                ),
              ],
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
      },
    );

    if (saved != true) return;
    if (titleController.text.trim().isEmpty) return;
    await CategoryPlanWriter.upsertPlan(
      id: plan?.id,
      categoryId: category.id,
      cadence: cadence,
      title: titleController.text,
      body: bodyController.text,
    );
    ref.read(appRefreshProvider.notifier).bump();
  }

  Future<void> _confirmDeletePlan(
      BuildContext context, CategoryPlan plan) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete plan?'),
        content: const Text('This will remove the plan permanently.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await CategoryPlanWriter.deletePlan(plan.id);
    ref.read(appRefreshProvider.notifier).bump();
  }

  static String _formatDate(DateTime dt) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)}';
  }

  static String _formatValue(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }

  static String _cadenceLabel(PlanCadence cadence) => switch (cadence) {
        PlanCadence.daily => 'Daily',
        PlanCadence.weekly => 'Weekly',
        PlanCadence.monthly => 'Monthly',
        PlanCadence.yearly => 'Yearly',
      };
}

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
  _ColorOption('Red', '#EB5757'),
  _ColorOption('Teal', '#2D9C8C'),
];

const _iconOptions = [
  _IconOption('Category', Icons.category),
  _IconOption('Fitness', Icons.fitness_center),
  _IconOption('Food', Icons.restaurant),
  _IconOption('Finance', Icons.account_balance_wallet),
  _IconOption('Health', Icons.favorite),
  _IconOption('Star', Icons.star),
];

Color _parseColor(String hex) {
  final normalized = hex.replaceAll('#', '');
  final value = int.parse('FF$normalized', radix: 16);
  return Color(value);
}
