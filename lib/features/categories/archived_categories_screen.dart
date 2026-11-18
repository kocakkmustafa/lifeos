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

/// `/categories/archived` — Gümüş Erik (LIFE-UI-05, tuval Varlik4).
/// Arşivdeki kategoriler; yalnız "Geri al" kalır.
class ArchivedCategoriesScreen extends ConsumerWidget {
  const ArchivedCategoriesScreen({super.key});

  Future<void> _unarchive(
    BuildContext context,
    WidgetRef ref,
    Category category,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await CategoryWriter.setCategoryActive(category.id, true);
      ref.read(appRefreshProvider.notifier).bump();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.archivedCatsUnarchivedSnack)),
        );
      }
    } on TrackerLimitReached {
      if (context.mounted) {
        await showPaywall(context, contextLabel: l10n.paywallLabelTrackers);
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.archivedCatsActionFailedSnack)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    Widget body;
    try {
      final archived = ref
          .watch(allCategoriesProvider)
          .where((c) => !c.isActive)
          .toList();
      body = ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(s.archivedIntro, style: LifeType.caption(context)),
          const SizedBox(height: 12),
          if (archived.isEmpty)
            VarlikBNote(s.archivedEmpty)
          else
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < archived.length; i++)
                    VarlikBRow(
                      key: ValueKey('archived_cat_${archived[i].id}'),
                      title: archived[i].title,
                      subtitle: [
                        _typeLabel(l10n, archived[i].valueType),
                        if (archived[i].unit.isNotEmpty) archived[i].unit,
                      ].join(' · '),
                      divider: i != archived.length - 1,
                      trailing: TextButton(
                        onPressed: () => _unarchive(context, ref, archived[i]),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(
                            kLifeTouchTarget,
                            kLifeTouchTarget,
                          ),
                          foregroundColor: p.accentText,
                        ),
                        child: Text(
                          s.undo,
                          style: LifeType.body(context)
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      );
    } catch (_) {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [VarlikBNote(s.catLoadFailed)],
      );
    }
    return LifeScreenScaffold(
      title: l10n.archivedCatsTitle,
      showBack: true,
      child: body,
    );
  }

  String _typeLabel(AppLocalizations l10n, CategoryValueType type) =>
      switch (type) {
        CategoryValueType.boolean => l10n.archivedCatsTypeBoolean,
        CategoryValueType.text => l10n.archivedCatsTypeText,
        CategoryValueType.scale => l10n.archivedCatsTypeScale,
        CategoryValueType.numeric => l10n.archivedCatsTypeNumeric,
      };
}
