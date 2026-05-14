// ignore_for_file: unreachable_switch_default
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/utils/icon_resolver.dart';
import 'package:lifeos/features/common/bottom_nav_bar.dart';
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
        leftLabel: 'Kategoriler',
        trailing: [
          InkWell(
            onTap: () => context.push('/settings/archive-center'),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 6),
              child: Text('Arşiv',
                  style: LifeType.caption(context)
                      .copyWith(color: LifeTokens.inkSecondary)),
            ),
          ),
          InkWell(
            onTap: () => _openCreate(context, ref),
            borderRadius: BorderRadius.circular(20),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Icon(Icons.add,
                  color: LifeTokens.inkSecondary, size: 18),
            ),
          ),
        ],
      );

      if (categories.isEmpty) {
        return LifePageScaffold(
          topBar: topBar,
          bottomBar: const AppBottomNavBar(),
          child: StateView.empty(
            title: 'Henüz kategori yok',
            message: 'Başlamak için ilk kategorini ekle.',
          ),
        );
      }

      return LifePageScaffold(
        topBar: topBar,
        bottomBar: const AppBottomNavBar(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text('Kategoriler',
                style: LifeType.h1(context).copyWith(fontSize: 24)),
            const SizedBox(height: LifeTokens.space4),
            TextField(
              controller: _searchController,
              style: LifeType.body(context),
              decoration: InputDecoration(
                hintText: 'Kategori ara',
                hintStyle: LifeType.body(context)
                    .copyWith(color: LifeTokens.inkTertiary),
                prefixIcon: const Icon(Icons.search,
                    color: LifeTokens.inkTertiary, size: 18),
                filled: true,
                fillColor: LifeTokens.bgInset,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: LifeTokens.line)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: LifeTokens.line)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                        color: LifeTokens.accent, width: 1.5)),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              StateView.empty(
                title: 'Eşleşme yok',
                message: 'Farklı bir arama dene.',
              ),
            ...filtered.map((category) {
              final isBuiltIn = builtInIds.contains(category.id);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: LifeTokens.bgInset,
                  borderRadius:
                      BorderRadius.circular(LifeTokens.radiusCard),
                  border: Border.all(color: LifeTokens.line),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _parseColor(category.colorHex),
                    child: Icon(
                      iconFromCodePoint(category.iconCodePoint),
                      color: LifeTokens.bgPrimary,
                      size: 18,
                    ),
                  ),
                  title: Text(category.title,
                      style: LifeType.body(context).copyWith(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text(
                    '${_typeLabel(category.valueType)}'
                    '${category.unit.isNotEmpty ? ' • ${category.unit}' : ''}'
                    '${category.isActive ? '' : ' • Pasif'}',
                    style: LifeType.caption(context),
                  ),
                  trailing: isBuiltIn
                      ? Chip(
                          label: Text('Hazır',
                              style:
                                  LifeType.caption(context).copyWith(
                                      color: LifeTokens.inkSecondary)),
                          backgroundColor: LifeTokens.bgPrimary,
                          side: const BorderSide(color: LifeTokens.line),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        )
                      : Switch(
                          value: category.isActive,
                          activeThumbColor: LifeTokens.accent,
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
                                          ? 'Kategori arşivden çıkarıldı'
                                          : 'Kategori arşivlendi',
                                    ),
                                  ),
                                );
                              }
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('İşlem başarısız'),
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
      );
    } catch (_) {
      return LifePageScaffold(
        topBar: const LifeTopBar(leftLabel: 'Kategoriler'),
        bottomBar: const AppBottomNavBar(),
        child: StateView.error(
          title: 'Kategoriler yüklenemedi',
          message: 'Lütfen tekrar dene.',
        ),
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
            title: const Text('Yeni Kategori'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Başlık'),
                ),
                DropdownButtonFormField<CategoryValueType>(
                  initialValue: selectedType,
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
                    DropdownMenuItem(
                      value: CategoryValueType.text,
                      child: Text('Metin'),
                    ),
                    DropdownMenuItem(
                      value: CategoryValueType.scale,
                      child: Text('Skala (1-10, 0-5)'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => selectedType = value);
                  },
                ),
                TextField(
                  controller: unitController,
                  decoration: const InputDecoration(labelText: 'Birim'),
                ),
                if (selectedType == CategoryValueType.scale) ...[
                  TextField(
                    controller: scaleMinController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Min'),
                  ),
                  TextField(
                    controller: scaleMaxController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Max'),
                  ),
                ],
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedColor,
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
                    setState(() => selectedColor = value);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<_IconOption>(
                  initialValue: selectedIcon,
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
                    setState(() => selectedIcon = value);
                  },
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
                child: const Text('Oluştur'),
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
      showError('İsim gerekli');
      return;
    }
    final normalizedTitle = title.toLowerCase();
    final existing = ref.read(allCategoriesProvider);
    final hasDuplicate = existing.any(
      (c) => c.title.trim().toLowerCase() == normalizedTitle,
    );
    if (hasDuplicate) {
      showError('İsim zaten kullanılıyor');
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
          const SnackBar(content: Text('Kategori oluşturuldu')),
        );
        context.push('/categories/$id');
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kategori oluşturulamadı')),
        );
      }
    }
  }

  String _typeLabel(CategoryValueType type) {
    switch (type) {
      case CategoryValueType.boolean:
        return 'Boolean';
      case CategoryValueType.text:
        return 'Metin';
      case CategoryValueType.scale:
        return 'Skala';
      case CategoryValueType.numeric:
      default:
        return 'Sayısal';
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
