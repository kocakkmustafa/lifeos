import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/domain/category_models.dart';
import '../../core/services/app_refresh.dart';
import '../../core/services/category_providers.dart';
import '../../core/utils/icon_resolver.dart';
import '../common/state_view.dart';

class ArchivedCategoriesScreen extends ConsumerWidget {
  const ArchivedCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    try {
      final categories = ref.watch(allCategoriesProvider);
      final archived = categories.where((c) => !c.isActive).toList();

      final appBar = AppBar(
        title: const Text('Archived Categories'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      );

      if (archived.isEmpty) {
        return Scaffold(
          appBar: appBar,
          body: StateView.empty(
            title: 'No archived titles',
            message: 'Archive a category to see it here.',
          ),
        );
      }

      return Scaffold(
        appBar: appBar,
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ...archived.map((category) {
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
                    '${category.unit.isNotEmpty ? ' • Unit: ${category.unit}' : ''}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Unarchive',
                    icon: const Icon(Icons.unarchive),
                    onPressed: () async {
                      try {
                        await CategoryWriter.setCategoryActive(category.id, true);
                        ref.read(appRefreshProvider.notifier).bump();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Category unarchived')),
                          );
                        }
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Action failed')),
                          );
                        }
                      }
                    },
                  ),
                ),
              );
            }),
          ],
        ),
      );
    } catch (_) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Archived Categories'),
          leading: Navigator.of(context).canPop()
              ? BackButton(onPressed: () => Navigator.of(context).maybePop())
              : null,
        ),
        body: StateView.error(
          title: 'Failed to load archived categories',
          message: 'Please try again.',
        ),
      );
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
        return 'Numeric';
    }
  }
}

Color _parseColor(String hex) {
  final normalized = hex.replaceAll('#', '');
  final value = int.parse('FF$normalized', radix: 16);
  return Color(value);
}
