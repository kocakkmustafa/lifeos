import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/utils/icon_resolver.dart';
import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class ArchivedCategoriesScreen extends ConsumerWidget {
  const ArchivedCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    try {
      final categories = ref.watch(allCategoriesProvider);
      final archived = categories.where((c) => !c.isActive).toList();

      final appBar = AppBar(
        title: Text(l10n.archivedCatsTitle),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      );

      if (archived.isEmpty) {
        return Scaffold(
          appBar: appBar,
          body: StateView.empty(
            title: l10n.archivedCatsEmptyTitle,
            message: l10n.archivedCatsEmptyMessage,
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
                      color: LifePalette.contrastingInk(
                        _parseColor(category.colorHex),
                      ),
                    ),
                  ),
                  title: Text(category.title),
                  subtitle: Text(
                    '${_typeLabel(l10n, category.valueType)}'
                    '${category.unit.isNotEmpty ? ' • ${l10n.archivedCatsUnitLabel(category.unit)}' : ''}',
                  ),
                  trailing: IconButton(
                    tooltip: l10n.archivedCatsUnarchiveTooltip,
                    icon: const Icon(Icons.unarchive),
                    onPressed: () async {
                      try {
                        await CategoryWriter.setCategoryActive(
                          category.id,
                          true,
                        );
                        ref.read(appRefreshProvider.notifier).bump();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.archivedCatsUnarchivedSnack),
                            ),
                          );
                        }
                      } on TrackerLimitReached {
                        if (context.mounted) {
                          await showPaywall(
                            context,
                            contextLabel: l10n.paywallLabelTrackers,
                          );
                        }
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.archivedCatsActionFailedSnack),
                            ),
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
          title: Text(l10n.archivedCatsTitle),
          leading: Navigator.of(context).canPop()
              ? BackButton(onPressed: () => Navigator.of(context).maybePop())
              : null,
        ),
        body: StateView.error(
          title: l10n.archivedCatsErrorTitle,
          message: l10n.archivedCatsErrorMessage,
        ),
      );
    }
  }

  String _typeLabel(AppLocalizations l10n, CategoryValueType type) {
    switch (type) {
      case CategoryValueType.boolean:
        return l10n.archivedCatsTypeBoolean;
      case CategoryValueType.text:
        return l10n.archivedCatsTypeText;
      case CategoryValueType.scale:
        return l10n.archivedCatsTypeScale;
      case CategoryValueType.numeric:
        return l10n.archivedCatsTypeNumeric;
    }
  }
}

Color _parseColor(String hex) {
  final normalized = hex.replaceAll('#', '');
  final value = int.parse('FF$normalized', radix: 16);
  return Color(value);
}
