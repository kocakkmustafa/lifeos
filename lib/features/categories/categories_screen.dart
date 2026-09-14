// ignore_for_file: unreachable_switch_default
import 'package:flutter/material.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/utils/icon_resolver.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    try {
      final categories = ref.watch(allCategoriesProvider);
      final builtInMap = ref.watch(builtInCategoryMapProvider);
      final builtInIds = builtInMap.values.toSet();
      final query = _searchController.text.trim().toLowerCase();
      final filtered = query.isEmpty
          ? categories
          : categories
                .where((c) => c.title.trim().toLowerCase().contains(query))
                .toList();

      final topBar = LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.categoriesTitle,
        trailing: [
          InkWell(
            onTap: () => context.push('/settings/archive-center'),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                AppLocalizations.of(context)!.categoriesArchive,
                style: LifeType.caption(
                  context,
                ).copyWith(color: LifePalette.of(context).inkSecondary),
              ),
            ),
          ),
          InkWell(
            onTap: () => _openCreate(context, ref),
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
        ],
      );

      if (categories.isEmpty) {
        return LifePageScaffold(
          topBar: topBar,
          bottomBar: const LifeMainTabs(activeId: 'me'),
          child: StateView.empty(
            title: AppLocalizations.of(context)!.categoriesEmptyTitle,
            message: AppLocalizations.of(context)!.categoriesEmptyMessage,
          ),
        );
      }

      return LifePageScaffold(
        topBar: topBar,
        bottomBar: const LifeMainTabs(activeId: 'me'),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(
              AppLocalizations.of(context)!.categoriesHeading,
              style: LifeType.h1(context).copyWith(fontSize: 24),
            ),
            const SizedBox(height: LifeTokens.space4),
            TextField(
              controller: _searchController,
              style: LifeType.body(context),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.categoriesSearchHint,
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
            if (filtered.isEmpty)
              StateView.empty(
                title: AppLocalizations.of(context)!.categoriesNoMatchTitle,
                message: AppLocalizations.of(context)!.categoriesNoMatchMessage,
              ),
            ...filtered.map((category) {
              final isBuiltIn = builtInIds.contains(category.id);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: LifePalette.of(context).bgInset,
                  borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  border: Border.all(color: LifePalette.of(context).line),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _parseColor(category.colorHex),
                      child: Icon(
                        iconFromCodePoint(category.iconCodePoint),
                        color: LifePalette.contrastingInk(
                          _parseColor(category.colorHex),
                        ),
                        size: 18,
                      ),
                    ),
                    title: Text(
                      category.title,
                      style: LifeType.body(
                        context,
                      ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    subtitle: Text(
                      '${_typeLabel(context, category.valueType)}'
                      '${category.unit.isNotEmpty ? ' • ${category.unit}' : ''}'
                      '${category.isActive ? '' : ' • ${AppLocalizations.of(context)!.categoriesInactive}'}',
                      style: LifeType.caption(context),
                    ),
                    trailing: isBuiltIn
                        ? Chip(
                            label: Text(
                              AppLocalizations.of(context)!.categoriesBuiltIn,
                              style: LifeType.caption(context).copyWith(
                                color: LifePalette.of(context).inkSecondary,
                              ),
                            ),
                            backgroundColor: LifePalette.of(context).bgPrimary,
                            side: BorderSide(
                              color: LifePalette.of(context).line,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          )
                        : Switch(
                            value: category.isActive,
                            activeThumbColor: LifePalette.of(context).accent,
                            onChanged: (v) async {
                              try {
                                await CategoryWriter.setCategoryActive(
                                  category.id,
                                  v,
                                );
                                ref.read(appRefreshProvider.notifier).bump();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        v
                                            ? AppLocalizations.of(
                                                context,
                                              )!.categoriesUnarchived
                                            : AppLocalizations.of(
                                                context,
                                              )!.categoriesArchived,
                                      ),
                                    ),
                                  );
                                }
                              } on TrackerLimitReached {
                                if (context.mounted) {
                                  await showPaywall(
                                    context,
                                    contextLabel: AppLocalizations.of(
                                      context,
                                    )!.paywallLabelTrackers,
                                  );
                                }
                              } catch (_) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.categoriesActionFailed,
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                    onTap: () => context.push('/categories/${category.id}'),
                  ),
                ),
              );
            }),
          ],
        ),
      );
    } catch (_) {
      return LifePageScaffold(
        topBar: LifeTopBar(
          leftLabel: AppLocalizations.of(context)!.categoriesTitle,
        ),
        bottomBar: const LifeMainTabs(activeId: 'me'),
        child: StateView.error(
          title: AppLocalizations.of(context)!.categoriesLoadFailedTitle,
          message: AppLocalizations.of(context)!.categoriesTryAgain,
        ),
      );
    }
  }

  Future<void> _openCreate(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final titleController = TextEditingController();
    final unitController = TextEditingController();
    final scaleMinController = TextEditingController();
    final scaleMaxController = TextEditingController();
    String selectedColor = _colorOptions.first.hex;
    _IconOption selectedIcon = _iconOptions.first;
    CategoryValueType selectedType = CategoryValueType.boolean;
    final created = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: Text(AppLocalizations.of(context)!.categoriesNewCategory),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(
                      context,
                    )!.categoriesFieldTitle,
                  ),
                ),
                DropdownButtonFormField<CategoryValueType>(
                  initialValue: selectedType,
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
                    setState(() => selectedType = value);
                  },
                ),
                TextField(
                  controller: unitController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(
                      context,
                    )!.categoriesFieldUnit,
                  ),
                ),
                if (selectedType == CategoryValueType.scale) ...[
                  TextField(
                    controller: scaleMinController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(
                        context,
                      )!.categoriesFieldMin,
                    ),
                  ),
                  TextField(
                    controller: scaleMaxController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(
                        context,
                      )!.categoriesFieldMax,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedColor,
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
                              Text(c.name),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => selectedColor = value);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<_IconOption>(
                  initialValue: selectedIcon,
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
                              Text(i.label),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => selectedIcon = value);
                  },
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
                child: Text(AppLocalizations.of(context)!.categoriesCreate),
              ),
            ],
          ),
        );
      },
    );

    if (created != true) return;
    final title = titleController.text.trim();
    final unitText = unitController.text.trim();
    void showError(String message) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }

    if (title.isEmpty) {
      showError(l10n.categoriesNameRequired);
      return;
    }
    final normalizedTitle = title.toLowerCase();
    final existing = ref.read(allCategoriesProvider);
    final hasDuplicate = existing.any(
      (c) => c.title.trim().toLowerCase() == normalizedTitle,
    );
    if (hasDuplicate) {
      showError(l10n.categoriesNameTaken);
      return;
    }
    final unit = selectedType == CategoryValueType.boolean ? 'count' : unitText;
    if (selectedType == CategoryValueType.numeric && unit.isEmpty) return;
    if (selectedType == CategoryValueType.scale &&
        (scaleMinController.text.trim().isEmpty ||
            scaleMaxController.text.trim().isEmpty)) {
      return;
    }
    final scaleMin = double.tryParse(scaleMinController.text.trim());
    final scaleMax = double.tryParse(scaleMaxController.text.trim());

    final orderIndex = ref.read(allCategoriesProvider).length;
    try {
      final id = await CategoryWriter.createCategory(
        title: title,
        unit: unit,
        colorHex: selectedColor,
        iconCodePoint: selectedIcon.icon.codePoint,
        iconFontFamily: 'MaterialIcons',
        valueType: selectedType,
        orderIndex: orderIndex,
        scaleMin: scaleMin,
        scaleMax: scaleMax,
      );
      ref.read(appRefreshProvider.notifier).bump();
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.categoriesCreated)));
        context.push('/categories/$id');
      }
    } on TrackerLimitReached {
      if (context.mounted) {
        await showPaywall(context, contextLabel: l10n.paywallLabelTrackers);
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.categoriesCreateFailed)));
      }
    }
  }

  String _typeLabel(BuildContext context, CategoryValueType type) {
    final l10n = AppLocalizations.of(context)!;
    switch (type) {
      case CategoryValueType.boolean:
        return l10n.categoriesTypeShortBoolean;
      case CategoryValueType.text:
        return l10n.categoriesTypeText;
      case CategoryValueType.scale:
        return l10n.categoriesTypeShortScale;
      case CategoryValueType.numeric:
      default:
        return l10n.categoriesTypeShortNumeric;
    }
  }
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
