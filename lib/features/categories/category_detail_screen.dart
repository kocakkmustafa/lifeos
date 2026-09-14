// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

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
    final entries =
        ref
            .watch(categoryEntriesProvider)
            .where((e) => e.categoryId == widget.categoryId)
            .toList()
          ..sort(
            (a, b) => b.occurredAt.millisecondsSinceEpoch.compareTo(
              a.occurredAt.millisecondsSinceEpoch,
            ),
          );
    final plans =
        ref
            .watch(categoryPlansProvider)
            .where((p) => p.categoryId == widget.categoryId)
            .toList()
          ..sort((a, b) => b.updatedAtEpochMs.compareTo(a.updatedAtEpochMs));
    final builtInMap = ref.watch(builtInCategoryMapProvider);
    final isBuiltIn = builtInMap.values.contains(widget.categoryId);

    if (category == null) {
      return LifePageScaffold(
        topBar: LifeTopBar(
          leftLabel: AppLocalizations.of(context)!.categoriesDetailFallback,
        ),
        child: Center(
          child: Text(AppLocalizations.of(context)!.categoriesNotFound),
        ),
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
                DateTime(
                  cutoff.year,
                  cutoff.month,
                  cutoff.day,
                ).millisecondsSinceEpoch;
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
    final avgValue = filteredEntries.isEmpty
        ? 0.0
        : totalValue / filteredEntries.length;

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.categoriesDetailFallback,
        trailing: [
          InkWell(
            onTap: () => _openEntryDialog(context, category),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Icon(
                Icons.add,
                color: LifePalette.of(context).inkSecondary,
                size: 18,
              ),
            ),
          ),
          if (!isBuiltIn)
            InkWell(
              onTap: () => _confirmDelete(context, category),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Icon(
                  Icons.delete_outline,
                  color: LifePalette.of(context).inkTertiary,
                  size: 18,
                ),
              ),
            ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          _sectionTitle(AppLocalizations.of(context)!.categoriesSectionDetails),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: LifePalette.of(context).bgInset,
              borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
              border: Border.all(color: LifePalette.of(context).line),
            ),
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(
                      context,
                    )!.categoriesFieldTitle,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _unitController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(
                      context,
                    )!.categoriesFieldUnit,
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<CategoryValueType>(
                  initialValue: _selectedType,
                  isExpanded: true,
                  isDense: false,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(
                      context,
                    )!.categoriesFieldType,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: CategoryValueType.boolean,
                      child: Text(
                        AppLocalizations.of(context)!.categoriesTypeBoolean,
                      ),
                    ),
                    DropdownMenuItem(
                      value: CategoryValueType.numeric,
                      child: Text(
                        AppLocalizations.of(context)!.categoriesTypeNumeric,
                      ),
                    ),
                    DropdownMenuItem(
                      value: CategoryValueType.text,
                      child: Text(
                        AppLocalizations.of(context)!.categoriesTypeText,
                      ),
                    ),
                    DropdownMenuItem(
                      value: CategoryValueType.scale,
                      child: Text(
                        AppLocalizations.of(context)!.categoriesTypeScale,
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _selectedType = value);
                  },
                ),
                const SizedBox(height: 10),
                Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(AppLocalizations.of(context)!.categoriesActive),
                    activeThumbColor: LifePalette.of(context).accent,
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _selectedColorHex,
                  isExpanded: true,
                  isDense: false,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(
                      context,
                    )!.categoriesFieldColor,
                  ),
                  items: _colorOptions
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.hex,
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 8,
                                backgroundColor: _parseColor(c.hex),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Builder(
                                  builder: (context) => Text(
                                    _categoryOptionLabel(
                                      AppLocalizations.of(context)!,
                                      c.name,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _selectedColorHex = value);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<_IconOption>(
                  initialValue: _selectedIcon,
                  isExpanded: true,
                  isDense: false,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(
                      context,
                    )!.categoriesFieldIcon,
                  ),
                  items: _iconOptions
                      .map(
                        (i) => DropdownMenuItem(
                          value: i,
                          child: Row(
                            children: [
                              Icon(i.icon),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Builder(
                                  builder: (context) => Text(
                                    _categoryOptionLabel(
                                      AppLocalizations.of(context)!,
                                      i.label,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _selectedIcon = value);
                  },
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LifePalette.of(context).accent,
                      foregroundColor: LifePalette.of(context).bgPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      try {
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
                        if (mounted) {
                          ref.read(appRefreshProvider.notifier).bump();
                        }
                      } on TrackerLimitReached {
                        if (!mounted) return;
                        await showPaywall(
                          context,
                          contextLabel: AppLocalizations.of(
                            context,
                          )!.paywallLabelTrackers,
                        );
                      } catch (_) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              AppLocalizations.of(context)!.genericError,
                            ),
                          ),
                        );
                      }
                    },
                    child: Text(AppLocalizations.of(context)!.categoriesSave),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle(AppLocalizations.of(context)!.categoriesSectionLogs),
          const SizedBox(height: 8),
          _filterChips(context),
          const SizedBox(height: 8),
          _summaryRow(
            context,
            totalValue,
            avgValue,
            filteredEntries.length,
            category,
          ),
          const SizedBox(height: 8),
          if (filteredEntries.isEmpty)
            Text(
              AppLocalizations.of(context)!.categoriesNoEntries,
              style: LifeType.caption(context),
            )
          else
            ...filteredEntries.map(
              (entry) => _entryTile(context, category, entry),
            ),
          const SizedBox(height: 20),
          _sectionTitle(AppLocalizations.of(context)!.categoriesSectionPlans),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: LifePalette.of(context).accent,
                foregroundColor: LifePalette.of(context).bgPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => _openPlanDialog(context, category),
              icon: const Icon(Icons.add, size: 16),
              label: Text(AppLocalizations.of(context)!.categoriesAddPlan),
            ),
          ),
          const SizedBox(height: 8),
          _planFilterChips(context),
          const SizedBox(height: 8),
          if (_filteredPlans(plans).isEmpty)
            Text(
              AppLocalizations.of(context)!.categoriesNoPlans,
              style: LifeType.caption(context),
            )
          else
            ..._filteredPlans(
              plans,
            ).map((plan) => _planTile(context, category, plan)),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Builder(
      builder: (context) {
        return Text(text.toUpperCase(), style: LifeType.sectionLabel(context));
      },
    );
  }

  Widget _entryTile(
    BuildContext context,
    Category category,
    CategoryEntry entry,
  ) {
    String valueLabel;
    switch (category.valueType) {
      case CategoryValueType.boolean:
        valueLabel = entry.valueBool == true
            ? AppLocalizations.of(context)!.categoriesYes
            : AppLocalizations.of(context)!.categoriesNo;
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
        AppLocalizations.of(
          context,
        )!.categoriesSourceLabel(entry.source!.trim()),
    ].join(' • ');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          title: Text(
            '${entry.dateKey} • $valueLabel',
            style: LifeType.body(
              context,
            ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          subtitle: subtitle.isEmpty
              ? null
              : Text(subtitle, style: LifeType.caption(context)),
          trailing: Icon(
            Icons.edit,
            color: LifePalette.of(context).inkTertiary,
            size: 18,
          ),
          onTap: () => _openEntryDialog(context, category, entry: entry),
        ),
      ),
    );
  }

  Widget _planTile(BuildContext context, Category category, CategoryPlan plan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          title: Text(
            plan.title,
            style: LifeType.body(
              context,
            ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          subtitle: Text(
            '${_cadenceLabel(context, plan.cadence)} • ${plan.body ?? '—'}',
            style: LifeType.caption(context),
          ),
          trailing: Icon(
            Icons.edit,
            color: LifePalette.of(context).inkTertiary,
            size: 18,
          ),
          onTap: () => _openPlanDialog(context, category, plan: plan),
          onLongPress: () => _confirmDeletePlan(context, plan),
        ),
      ),
    );
  }

  Widget _planFilterChips(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 8,
      children: [
        _chip(
          l10n.categoriesFilterAll,
          _planFilter == null,
          () => setState(() => _planFilter = null),
        ),
        _chip(
          l10n.categoriesCadenceDaily,
          _planFilter == PlanCadence.daily,
          () => setState(() => _planFilter = PlanCadence.daily),
        ),
        _chip(
          l10n.categoriesCadenceWeekly,
          _planFilter == PlanCadence.weekly,
          () => setState(() => _planFilter = PlanCadence.weekly),
        ),
        _chip(
          l10n.categoriesCadenceMonthly,
          _planFilter == PlanCadence.monthly,
          () => setState(() => _planFilter = PlanCadence.monthly),
        ),
        _chip(
          l10n.categoriesCadenceYearly,
          _planFilter == PlanCadence.yearly,
          () => setState(() => _planFilter = PlanCadence.yearly),
        ),
        _chip(
          l10n.categoriesFilterWithNotes,
          _filterHasNotes,
          () => setState(() => _filterHasNotes = !_filterHasNotes),
        ),
        _chip(
          l10n.categoriesFilterRecent,
          _filterRecent,
          () => setState(() => _filterRecent = !_filterRecent),
        ),
      ],
    );
  }

  List<CategoryPlan> _filteredPlans(List<CategoryPlan> plans) {
    var filtered = plans;
    if (_planFilter != null) {
      filtered = filtered.where((p) => p.cadence == _planFilter).toList();
    }
    if (_filterHasNotes) {
      filtered = filtered
          .where((p) => (p.body ?? '').trim().isNotEmpty)
          .toList();
    }
    if (_filterRecent) {
      final cutoff = DateTime.now().subtract(const Duration(days: 7));
      final cutoffMs = DateTime(
        cutoff.year,
        cutoff.month,
        cutoff.day,
      ).millisecondsSinceEpoch;
      filtered = filtered.where((p) => p.updatedAtEpochMs >= cutoffMs).toList();
    }
    return filtered;
  }

  Widget _filterChips(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 8,
      children: [
        _chip(
          l10n.categoriesFilterAll,
          _filterDays <= 0,
          () => setState(() => _filterDays = 0),
        ),
        _chip(
          l10n.categoriesFilter7d,
          _filterDays == 7,
          () => setState(() => _filterDays = 7),
        ),
        _chip(
          l10n.categoriesFilter30d,
          _filterDays == 30,
          () => setState(() => _filterDays = 30),
        ),
        _chip(
          l10n.categoriesFilter90d,
          _filterDays == 90,
          () => setState(() => _filterDays = 90),
        ),
      ],
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: LifePalette.of(context).accent.withValues(alpha: 0.18),
      backgroundColor: LifePalette.of(context).bgInset,
      side: BorderSide(
        color: selected
            ? LifePalette.of(context).accent
            : LifePalette.of(context).line,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onSelected: (_) => onTap(),
    );
  }

  Widget _summaryRow(
    BuildContext context,
    double total,
    double avg,
    int count,
    Category category,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(child: _summaryCard(l10n.categoriesSummaryCount, '$count')),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryCard(
            l10n.categoriesSummaryTotal,
            '${_formatValue(total)} ${category.unit}',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryCard(
            l10n.categoriesSummaryAvg,
            '${_formatValue(avg)} ${category.unit}',
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(String title, String value) {
    return Builder(
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: LifePalette.of(context).bgInset,
            borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
            border: Border.all(color: LifePalette.of(context).line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: LifeType.sectionLabel(context)),
              const SizedBox(height: 6),
              Text(
                value,
                style: LifeType.numInline(
                  context,
                ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
      },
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
              scrollable: true,
              title: Text(
                entry == null
                    ? AppLocalizations.of(context)!.categoriesNewEntry
                    : AppLocalizations.of(context)!.categoriesEditEntry,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        Text(_formatDate(selectedDate)),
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
                          child: Text(
                            AppLocalizations.of(context)!.categoriesPickDate,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isBoolean)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        AppLocalizations.of(context)!.categoriesCompleted,
                      ),
                      activeThumbColor: LifePalette.of(context).accent,
                      value: boolValue,
                      onChanged: (v) => setState(() => boolValue = v),
                    )
                  else if (isScale)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(
                            context,
                          )!.categoriesValueWithUnit(category.unit),
                        ),
                        Slider(
                          value: scaleValue,
                          min: category.scaleMin ?? 0,
                          max: category.scaleMax ?? 10,
                          divisions: 20,
                          label: scaleValue.toStringAsFixed(1),
                          activeColor: LifePalette.of(context).accent,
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
                            ? AppLocalizations.of(context)!.categoriesTypeText
                            : AppLocalizations.of(
                                context,
                              )!.categoriesValueWithUnit(category.unit),
                      ),
                    ),
                  TextField(
                    controller: noteController,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(
                        context,
                      )!.categoriesFieldNote,
                    ),
                  ),
                  TextField(
                    controller: sourceController,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(
                        context,
                      )!.categoriesFieldSource,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(AppLocalizations.of(context)!.categoriesCancel),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: LifePalette.of(context).accent,
                    foregroundColor: LifePalette.of(context).bgPrimary,
                  ),
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(AppLocalizations.of(context)!.categoriesSave),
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
    final note = noteController.text.trim().isEmpty
        ? null
        : noteController.text.trim();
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
        title: Text(AppLocalizations.of(context)!.categoriesDeleteConfirmTitle),
        content: Text(
          AppLocalizations.of(context)!.categoriesDeleteConfirmBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.categoriesCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: LifePalette.of(context).danger,
              foregroundColor: LifePalette.of(context).bgPrimary,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.categoriesDelete),
          ),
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
            title: Text(
              plan == null
                  ? AppLocalizations.of(context)!.categoriesNewPlan
                  : AppLocalizations.of(context)!.categoriesEditPlan,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<PlanCadence>(
                  initialValue: cadence,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(
                      context,
                    )!.categoriesFieldCadence,
                  ),
                  items: PlanCadence.values
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(_cadenceLabel(context, c)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => cadence = value);
                  },
                ),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(
                      context,
                    )!.categoriesFieldTitle,
                  ),
                ),
                TextField(
                  controller: bodyController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(
                      context,
                    )!.categoriesFieldDetailOptional,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(AppLocalizations.of(context)!.categoriesCancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: LifePalette.of(context).accent,
                  foregroundColor: LifePalette.of(context).bgPrimary,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(AppLocalizations.of(context)!.categoriesSave),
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
    BuildContext context,
    CategoryPlan plan,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.categoriesDeletePlanTitle),
        content: Text(AppLocalizations.of(context)!.categoriesDeletePlanBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.categoriesCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: LifePalette.of(context).danger,
              foregroundColor: LifePalette.of(context).bgPrimary,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.categoriesDelete),
          ),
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

  String _cadenceLabel(
    BuildContext context,
    PlanCadence cadence,
  ) => switch (cadence) {
    PlanCadence.daily => AppLocalizations.of(context)!.categoriesCadenceDaily,
    PlanCadence.weekly => AppLocalizations.of(context)!.categoriesCadenceWeekly,
    PlanCadence.monthly => AppLocalizations.of(
      context,
    )!.categoriesCadenceMonthly,
    PlanCadence.yearly => AppLocalizations.of(context)!.categoriesCadenceYearly,
  };
}

String _categoryOptionLabel(AppLocalizations l10n, String label) =>
    switch (label) {
      'Default' => l10n.trackersColorDefault,
      'Blue' => l10n.trackersColorBlue,
      'Green' => l10n.trackersColorGreen,
      'Orange' => l10n.trackersColorOrange,
      'Purple' => l10n.trackersColorPurple,
      'Red' => l10n.trackersColorRed,
      'Teal' => l10n.trackersColorTeal,
      'Category' => l10n.categoriesDetailFallback,
      'Fitness' => l10n.trackersIconFitness,
      'Food' => l10n.trackersIconFood,
      'Finance' => l10n.finance,
      'Health' => l10n.health,
      'Star' => l10n.trackersIconStar,
      _ => label,
    };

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
