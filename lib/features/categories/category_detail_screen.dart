// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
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
      return const LifePageScaffold(
        topBar: LifeTopBar(leftLabel: 'Kategori'),
        child: Center(child: Text('Kategori bulunamadı')),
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

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: 'Kategori · ${category.title}',
        trailing: [
          InkWell(
            onTap: () => _openEntryDialog(context, category),
            borderRadius: BorderRadius.circular(20),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Icon(Icons.add,
                  color: LifeTokens.inkSecondary, size: 18),
            ),
          ),
          if (!isBuiltIn)
            InkWell(
              onTap: () => _confirmDelete(context, category),
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Icon(Icons.delete_outline,
                    color: LifeTokens.inkTertiary, size: 18),
              ),
            ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          _sectionTitle('Detaylar'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: LifeTokens.bgInset,
              borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
              border: Border.all(color: LifeTokens.line),
            ),
            child: Column(
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Başlık'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _unitController,
                    decoration: const InputDecoration(labelText: 'Birim'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<CategoryValueType>(
                    initialValue: _selectedType,
                    decoration: const InputDecoration(labelText: 'Tip'),
                    items: const [
                      DropdownMenuItem(
                        value: CategoryValueType.boolean,
                        child: Text('Boolean (yap / yapma)'),
                      ),
                      DropdownMenuItem(
                        value: CategoryValueType.numeric,
                        child: Text('Sayısal (kg, dk, ₺, adet)'),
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
                    title: const Text('Aktif'),
                    activeThumbColor: LifeTokens.accent,
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedColorHex,
                    decoration: const InputDecoration(labelText: 'Renk'),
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
                    decoration: const InputDecoration(labelText: 'İkon'),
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
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LifeTokens.accent,
                        foregroundColor: LifeTokens.bgPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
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
                      child: const Text('Kaydet'),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          _sectionTitle('Log Kayıtları'),
          const SizedBox(height: 8),
          _filterChips(),
          const SizedBox(height: 8),
          _summaryRow(totalValue, avgValue, filteredEntries.length, category),
          const SizedBox(height: 8),
          if (filteredEntries.isEmpty)
            Text('Henüz kayıt yok.', style: LifeType.caption(context))
          else
            ...filteredEntries
                .map((entry) => _entryTile(context, category, entry)),
          const SizedBox(height: 20),
          _sectionTitle('Planlar'),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: LifeTokens.accent,
                foregroundColor: LifeTokens.bgPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => _openPlanDialog(context, category),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Plan ekle'),
            ),
          ),
          const SizedBox(height: 8),
          _planFilterChips(),
          const SizedBox(height: 8),
          if (_filteredPlans(plans).isEmpty)
            Text('Henüz plan yok.', style: LifeType.caption(context))
          else
            ..._filteredPlans(plans)
                .map((plan) => _planTile(context, category, plan)),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Builder(builder: (context) {
      return Text(text.toUpperCase(), style: LifeType.sectionLabel(context));
    });
  }

  Widget _entryTile(
      BuildContext context, Category category, CategoryEntry entry) {
    String valueLabel;
    switch (category.valueType) {
      case CategoryValueType.boolean:
        valueLabel = entry.valueBool == true ? 'Evet' : 'Hayır';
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
        'Kaynak: ${entry.source!.trim()}',
    ].join(' • ');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.line),
      ),
      child: ListTile(
        title: Text('${entry.dateKey} • $valueLabel',
            style: LifeType.body(context).copyWith(
                fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: subtitle.isEmpty
            ? null
            : Text(subtitle, style: LifeType.caption(context)),
        trailing: const Icon(Icons.edit,
            color: LifeTokens.inkTertiary, size: 18),
        onTap: () => _openEntryDialog(context, category, entry: entry),
      ),
    );
  }

  Widget _planTile(BuildContext context, Category category, CategoryPlan plan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.line),
      ),
      child: ListTile(
        title: Text(plan.title,
            style: LifeType.body(context).copyWith(
                fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(
            '${_cadenceLabel(plan.cadence)} • ${plan.body ?? '—'}',
            style: LifeType.caption(context)),
        trailing: const Icon(Icons.edit,
            color: LifeTokens.inkTertiary, size: 18),
        onTap: () => _openPlanDialog(context, category, plan: plan),
        onLongPress: () => _confirmDeletePlan(context, plan),
      ),
    );
  }

  Widget _planFilterChips() {
    return Wrap(
      spacing: 8,
      children: [
        _chip('Tümü', _planFilter == null,
            () => setState(() => _planFilter = null)),
        _chip('Günlük', _planFilter == PlanCadence.daily,
            () => setState(() => _planFilter = PlanCadence.daily)),
        _chip('Haftalık', _planFilter == PlanCadence.weekly,
            () => setState(() => _planFilter = PlanCadence.weekly)),
        _chip('Aylık', _planFilter == PlanCadence.monthly,
            () => setState(() => _planFilter = PlanCadence.monthly)),
        _chip('Yıllık', _planFilter == PlanCadence.yearly,
            () => setState(() => _planFilter = PlanCadence.yearly)),
        _chip('Notlu', _filterHasNotes,
            () => setState(() => _filterHasNotes = !_filterHasNotes)),
        _chip('Yeni', _filterRecent,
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
        _chip('Tümü', _filterDays <= 0, () => setState(() => _filterDays = 0)),
        _chip('7g', _filterDays == 7, () => setState(() => _filterDays = 7)),
        _chip('30g', _filterDays == 30, () => setState(() => _filterDays = 30)),
        _chip('90g', _filterDays == 90, () => setState(() => _filterDays = 90)),
      ],
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: LifeTokens.accent.withValues(alpha: 0.18),
      backgroundColor: LifeTokens.bgInset,
      side: BorderSide(
          color: selected ? LifeTokens.accent : LifeTokens.line),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8)),
      onSelected: (_) => onTap(),
    );
  }

  Widget _summaryRow(double total, double avg, int count, Category category) {
    return Row(
      children: [
        Expanded(
          child: _summaryCard('Kayıt', '$count'),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryCard(
              'Toplam', '${_formatValue(total)} ${category.unit}'),
        ),
        const SizedBox(width: 8),
        Expanded(
          child:
              _summaryCard('Ort.', '${_formatValue(avg)} ${category.unit}'),
        ),
      ],
    );
  }

  Widget _summaryCard(String title, String value) {
    return Builder(builder: (context) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifeTokens.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: LifeType.sectionLabel(context)),
            const SizedBox(height: 6),
            Text(value,
                style: LifeType.numInline(context).copyWith(
                    fontSize: 15, fontWeight: FontWeight.w600)),
          ],
        ),
      );
    });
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
              title: Text(entry == null ? 'Yeni Kayıt' : 'Kaydı Düzenle'),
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
                        child: const Text('Tarih seç'),
                      ),
                    ],
                  ),
                  if (isBoolean)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Tamamlandı'),
                      activeThumbColor: LifeTokens.accent,
                      value: boolValue,
                      onChanged: (v) => setState(() => boolValue = v),
                    )
                  else if (isScale)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context)!
                            .categoriesValueWithUnit(category.unit)),
                        Slider(
                          value: scaleValue,
                          min: category.scaleMin ?? 0,
                          max: category.scaleMax ?? 10,
                          divisions: 20,
                          label: scaleValue.toStringAsFixed(1),
                          activeColor: LifeTokens.accent,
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
                            ? 'Metin'
                            : AppLocalizations.of(context)!
                                .categoriesValueWithUnit(category.unit),
                      ),
                    ),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(labelText: 'Not'),
                  ),
                  TextField(
                    controller: sourceController,
                    decoration: const InputDecoration(labelText: 'Kaynak'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('İptal'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: LifeTokens.accent,
                    foregroundColor: LifeTokens.bgPrimary,
                  ),
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Kaydet'),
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
        title: const Text('Kategori silinsin mi?'),
        content: const Text(
            'Bu kategori altındaki tüm kayıtlar silinecek.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('İptal')),
          FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: LifeTokens.danger,
                foregroundColor: LifeTokens.bgPrimary,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sil')),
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
            title: Text(plan == null ? 'Yeni Plan' : 'Planı Düzenle'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<PlanCadence>(
                  initialValue: cadence,
                  decoration: const InputDecoration(labelText: 'Sıklık'),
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
                  decoration: const InputDecoration(labelText: 'Başlık'),
                ),
                TextField(
                  controller: bodyController,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'Detay (opsiyonel)'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('İptal'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: LifeTokens.accent,
                  foregroundColor: LifeTokens.bgPrimary,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Kaydet'),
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
        title: const Text('Plan silinsin mi?'),
        content: const Text('Bu plan kalıcı olarak silinecek.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('İptal')),
          FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: LifeTokens.danger,
                foregroundColor: LifeTokens.bgPrimary,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sil')),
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
        PlanCadence.daily => 'Günlük',
        PlanCadence.weekly => 'Haftalık',
        PlanCadence.monthly => 'Aylık',
        PlanCadence.yearly => 'Yıllık',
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
