import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/features/categories/varlik_b_parts.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_varlik_b.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/categories/:id` — Gümüş Erik (LIFE-UI-05, tuval Varlik2).
///
/// Okuma ekranı: ayarlar, dönem özeti, kayıtlar, planlar. Düzenleme, kayıt
/// ekleme/düzeltme ve plan formları yoktur (sohbet bu türleri yazamaz:
/// bağlantı "Sohbette sor"). Etkin anahtarı ve kategori silme onayı kalır.
class CategoryDetailScreen extends ConsumerStatefulWidget {
  const CategoryDetailScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  ConsumerState<CategoryDetailScreen> createState() =>
      _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends ConsumerState<CategoryDetailScreen> {
  int _filterDays = 30;
  PlanCadence? _planFilter;
  bool _filterHasNotes = false;
  bool _filterRecent = false;

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final category = ref.watch(categoryByIdProvider(widget.categoryId));
    final entries =
        ref
            .watch(categoryEntriesProvider)
            .where((e) => e.categoryId == widget.categoryId)
            .toList()
          ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    final plans =
        ref
            .watch(categoryPlansProvider)
            .where((x) => x.categoryId == widget.categoryId)
            .toList()
          ..sort((a, b) => b.updatedAtEpochMs.compareTo(a.updatedAtEpochMs));
    final isBuiltIn = ref
        .watch(builtInCategoryMapProvider)
        .values
        .contains(widget.categoryId);

    if (category == null) {
      return LifeScreenScaffold(
        title: l10n.categoriesDetailFallback,
        showBack: true,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [VarlikBNote(s.catNotFound)],
        ),
      );
    }

    final cutoff = DateTime.now().subtract(Duration(days: _filterDays));
    final cutoffMs = DateTime(
      cutoff.year,
      cutoff.month,
      cutoff.day,
    ).millisecondsSinceEpoch;
    final filtered = _filterDays <= 0
        ? entries
        : entries.where((e) => e.dateEpochMs >= cutoffMs).toList();

    double total;
    switch (category.valueType) {
      case CategoryValueType.boolean:
        total = filtered
            .where((e) => e.valueBool == true || e.value > 0)
            .length
            .toDouble();
      case CategoryValueType.text:
        total = filtered
            .where((e) => (e.valueText ?? '').isNotEmpty)
            .length
            .toDouble();
      case CategoryValueType.scale:
      case CategoryValueType.numeric:
        total = filtered.fold<double>(
          0,
          (sum, e) => sum + (e.valueNum ?? e.value),
        );
    }
    final avg = filtered.isEmpty ? 0.0 : total / filtered.length;
    final unit = category.unit == 'count' ? '' : category.unit;
    String withUnit(double v) =>
        unit.isEmpty ? varlikBNumber(v) : '${varlikBNumber(v)} $unit';
    final shownPlans = _filteredPlans(plans);

    return LifeScreenScaffold(
      title: category.title,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          LifeHeroCard(
            label: s.catSumLabel,
            value: withUnit(total),
            caption: _rangeLabel(s),
            stats: [
              LifeHeroStat(s.catEntryCount, '${filtered.length}'),
              LifeHeroStat(s.catAvgLabel, withUnit(avg)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final d in const [0, 7, 30, 90])
                LifeChip(
                  label: d == 0 ? s.catRangeAll : s.catRangeDays(d),
                  selected: _filterDays == d,
                  onTap: () => setState(() => _filterDays = d),
                ),
            ],
          ),
          VarlikBLabel(s.catSettings),
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                VarlikBRow(
                  title: s.catType,
                  value: _typeLabel(l10n, category.valueType),
                ),
                if (unit.isNotEmpty) VarlikBRow(title: s.catUnit, value: unit),
                VarlikBRow(
                  title: s.catState,
                  divider: false,
                  value: isBuiltIn ? s.catBuiltIn : null,
                  subtitle: isBuiltIn
                      ? null
                      : (category.isActive
                            ? s.catStateActive
                            : s.catStateArchived),
                  trailing: isBuiltIn
                      ? null
                      : Semantics(
                          label: s.catSwitchLabel,
                          child: Switch(
                            value: category.isActive,
                            activeThumbColor: p.accent,
                            onChanged: (v) => _setActive(context, category, v),
                          ),
                        ),
                ),
              ],
            ),
          ),
          VarlikBLabel(s.catRecords),
          if (filtered.isEmpty)
            VarlikBNote(s.catNoEntries)
          else
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < filtered.length; i++)
                    _entryRow(
                      l10n,
                      category,
                      filtered[i],
                      i == filtered.length - 1,
                    ),
                ],
              ),
            ),
          VarlikBLabel(s.catPlans),
          Wrap(
            spacing: 8,
            children: [
              LifeChip(
                label: l10n.categoriesFilterAll,
                selected: _planFilter == null,
                onTap: () => setState(() => _planFilter = null),
              ),
              for (final c in PlanCadence.values)
                LifeChip(
                  label: _cadenceLabel(l10n, c),
                  selected: _planFilter == c,
                  onTap: () => setState(() => _planFilter = c),
                ),
              LifeChip(
                label: l10n.categoriesFilterWithNotes,
                selected: _filterHasNotes,
                onTap: () => setState(() => _filterHasNotes = !_filterHasNotes),
              ),
              LifeChip(
                label: l10n.categoriesFilterRecent,
                selected: _filterRecent,
                onTap: () => setState(() => _filterRecent = !_filterRecent),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (shownPlans.isEmpty)
            VarlikBNote(s.catNoPlans)
          else
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < shownPlans.length; i++)
                    VarlikBRow(
                      title: shownPlans[i].title,
                      subtitle:
                          '${_cadenceLabel(l10n, shownPlans[i].cadence)} · ${shownPlans[i].body ?? '—'}',
                      divider: i != shownPlans.length - 1,
                    ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          LifeChatLink(label: s.chatAsk),
          if (!isBuiltIn) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: const Key('category_delete_button'),
                onPressed: () => _confirmDelete(context, category),
                style: TextButton.styleFrom(
                  minimumSize: const Size(kLifeTouchTarget, kLifeTouchTarget),
                  foregroundColor: p.danger,
                ),
                child: Text(s.catDelete),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _rangeLabel(LifeStrings s) =>
      _filterDays <= 0 ? s.catRangeAll : s.catRangeDays(_filterDays);

  Widget _entryRow(
    AppLocalizations l10n,
    Category category,
    CategoryEntry entry,
    bool last,
  ) {
    final valueLabel = switch (category.valueType) {
      CategoryValueType.boolean =>
        entry.valueBool == true ? l10n.categoriesYes : l10n.categoriesNo,
      CategoryValueType.text => entry.valueText ?? '',
      CategoryValueType.scale || CategoryValueType.numeric =>
        '${varlikBNumber(entry.valueNum ?? entry.value)} ${category.unit == 'count' ? '' : category.unit}'
            .trim(),
    };
    final sub = [
      if (entry.note != null && entry.note!.trim().isNotEmpty)
        entry.note!.trim(),
      if (entry.source != null && entry.source!.trim().isNotEmpty)
        l10n.categoriesSourceLabel(entry.source!.trim()),
    ].join(' · ');
    return VarlikBRow(
      title: entry.dateKey,
      value: valueLabel,
      subtitle: sub.isEmpty ? null : sub,
      divider: !last,
    );
  }

  List<CategoryPlan> _filteredPlans(List<CategoryPlan> plans) {
    var out = plans;
    if (_planFilter != null) {
      out = out.where((x) => x.cadence == _planFilter).toList();
    }
    if (_filterHasNotes) {
      out = out.where((x) => (x.body ?? '').trim().isNotEmpty).toList();
    }
    if (_filterRecent) {
      final c = DateTime.now().subtract(const Duration(days: 7));
      final ms = DateTime(c.year, c.month, c.day).millisecondsSinceEpoch;
      out = out.where((x) => x.updatedAtEpochMs >= ms).toList();
    }
    return out;
  }

  Future<void> _setActive(
    BuildContext context,
    Category category,
    bool value,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await CategoryWriter.setCategoryActive(category.id, value);
      if (mounted) ref.read(appRefreshProvider.notifier).bump();
    } on TrackerLimitReached {
      if (!context.mounted) return;
      await showPaywall(context, contextLabel: l10n.paywallLabelTrackers);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.genericError)));
    }
  }

  Future<void> _confirmDelete(BuildContext context, Category category) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.categoriesDeleteConfirmTitle),
        content: Text(l10n.categoriesDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.categoriesCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: LifePalette.of(ctx).danger,
              foregroundColor: LifePalette.of(ctx).bgPrimary,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.categoriesDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await CategoryWriter.deleteCategory(category.id);
    if (!mounted) return;
    ref.read(appRefreshProvider.notifier).bump();
    Navigator.of(this.context).pop();
  }

  String _typeLabel(AppLocalizations l10n, CategoryValueType type) =>
      switch (type) {
        CategoryValueType.boolean => l10n.categoriesTypeBoolean,
        CategoryValueType.text => l10n.categoriesTypeText,
        CategoryValueType.scale => l10n.categoriesTypeScale,
        CategoryValueType.numeric => l10n.categoriesTypeNumeric,
      };

  String _cadenceLabel(AppLocalizations l10n, PlanCadence c) => switch (c) {
    PlanCadence.daily => l10n.categoriesCadenceDaily,
    PlanCadence.weekly => l10n.categoriesCadenceWeekly,
    PlanCadence.monthly => l10n.categoriesCadenceMonthly,
    PlanCadence.yearly => l10n.categoriesCadenceYearly,
  };
}
