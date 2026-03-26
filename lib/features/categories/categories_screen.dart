// ignore_for_file: unreachable_switch_default
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/utils/icon_resolver.dart';
import 'package:lifeos/features/common/back_fab.dart';
import 'package:lifeos/features/common/bottom_nav_bar.dart';
import 'package:lifeos/features/common/state_view.dart';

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

      final appBar = AppBar(
        title: const Text('Categories'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
        actions: [
          TextButton(
            onPressed: () => context.push('/settings/archive-center'),
            child: const Text('Archived'),
          ),
          IconButton(
            tooltip: 'Add',
            icon: const Icon(Icons.add),
            onPressed: () => _openCreate(context, ref),
          ),
        ],
      );

      if (categories.isEmpty) {
        return Scaffold(
          appBar: appBar,
          body: StateView.empty(
            title: 'No categories yet',
            message: 'Add your first category to get started.',
          ),
          bottomNavigationBar: const AppBottomNavBar(),
          floatingActionButton: const AppBackFab(),
          floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        );
      }

      return Scaffold(
        appBar: appBar,
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search categories',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              StateView.empty(
                title: 'No matches',
                message: 'Try a different search.',
              ),
            ...filtered.map((category) {
              final isBuiltIn = builtInIds.contains(category.id);
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _parseColor(category.colorHex),
                    child: Icon(
                      iconFromCodePoint(category.iconCodePoint),
                      color: Colors.white,
                    ),
                  ),
                  title: Text(category.title),
                  subtitle: Text(
                    '${_typeLabel(category.valueType)}'
                    '${category.unit.isNotEmpty ? ' • Unit: ${category.unit}' : ''}'
                    '${category.isActive ? '' : ' • Inactive'}',
                  ),
                  trailing: isBuiltIn
                      ? const Chip(label: Text('Built-in'))
                      : Switch(
                          value: category.isActive,
                          onChanged: (v) async {
                            try {
                              await CategoryWriter.setCategoryActive(
                                  category.id, v);
                              ref.read(appRefreshProvider.notifier).bump();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      v
                                          ? 'Category unarchived'
                                          : 'Category archived',
                                    ),
                                  ),
                                );
                              }
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Action failed'),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                  onTap: () => context.push('/categories/${category.id}'),
                ),
              );
            }),
          ],
        ),
        bottomNavigationBar: const AppBottomNavBar(),
        floatingActionButton: const AppBackFab(),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      );
    } catch (_) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Categories'),
          leading: Navigator.of(context).canPop()
              ? BackButton(onPressed: () => Navigator.of(context).maybePop())
              : null,
        ),
        body: StateView.error(
          title: 'Failed to load categories',
          message: 'Please try again.',
        ),
        bottomNavigationBar: const AppBottomNavBar(),
        floatingActionButton: const AppBackFab(),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      );
    }
  }

  Future<void> _openCreate(BuildContext context, WidgetRef ref) async {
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
            title: const Text('New Category'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                DropdownButtonFormField<CategoryValueType>(
                  initialValue: selectedType,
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
                    DropdownMenuItem(
                      value: CategoryValueType.text,
                      child: Text('Text'),
                    ),
                    DropdownMenuItem(
                      value: CategoryValueType.scale,
                      child: Text('Scale (1-10, 0-5)'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => selectedType = value);
                  },
                ),
                TextField(
                  controller: unitController,
                  decoration: const InputDecoration(labelText: 'Unit'),
                ),
                if (selectedType == CategoryValueType.scale) ...[
                  TextField(
                    controller: scaleMinController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Scale min'),
                  ),
                  TextField(
                    controller: scaleMaxController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Scale max'),
                  ),
                ],
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedColor,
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
                    setState(() => selectedColor = value);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<_IconOption>(
                  initialValue: selectedIcon,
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
                    setState(() => selectedIcon = value);
                  },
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
                child: const Text('Create'),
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }

    if (title.isEmpty) {
      showError('Name required');
      return;
    }
    final normalizedTitle = title.toLowerCase();
    final existing = ref.read(allCategoriesProvider);
    final hasDuplicate = existing.any(
      (c) => c.title.trim().toLowerCase() == normalizedTitle,
    );
    if (hasDuplicate) {
      showError('Name already exists');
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Category created')),
        );
        context.push('/categories/$id');
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to create category')),
        );
      }
    }
  }

  String _typeLabel(CategoryValueType type) {
    switch (type) {
      case CategoryValueType.boolean:
        return 'Boolean';
      case CategoryValueType.text:
        return 'Text';
      case CategoryValueType.scale:
        return 'Scale';
      case CategoryValueType.numeric:
      default:
        return 'Numeric';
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
