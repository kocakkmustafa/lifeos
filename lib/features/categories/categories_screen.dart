import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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

/// `/categories` — Gümüş Erik (LIFE-UI-05, tuval Varlik2).
///
/// Okuma ekranı: kayıtların hangi türde tutulduğu. Kategori kurma/düzenleme
/// formu yoktur; kategori sohbetin yazabildiği bir tür değildir, bu yüzden
/// bağlantı "Sohbette sor" der.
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

  Future<void> _toggle(BuildContext context, Category c, bool v) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await CategoryWriter.setCategoryActive(c.id, v);
      ref.read(appRefreshProvider.notifier).bump();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              v ? l10n.categoriesUnarchived : l10n.categoriesArchived,
            ),
          ),
        );
      }
    } on TrackerLimitReached {
      if (context.mounted) {
        await showPaywall(context, contextLabel: l10n.paywallLabelTrackers);
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.categoriesActionFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final categories = ref.watch(allCategoriesProvider);
    final builtInIds = ref.watch(builtInCategoryMapProvider).values.toSet();
    final query = _searchController.text.trim().toLowerCase();
    final visible = categories.where((c) => c.isActive).toList();
    final archivedCount = categories.length - visible.length;
    final filtered = query.isEmpty
        ? categories
        : categories
              .where((c) => c.title.trim().toLowerCase().contains(query))
              .toList();

    final children = <Widget>[
      Text(s.catIntro, style: LifeType.caption(context)),
      const SizedBox(height: 12),
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
        child: TextField(
          controller: _searchController,
          style: LifeType.body(context),
          decoration: InputDecoration(
            hintText: l10n.categoriesSearchHint,
            hintStyle: LifeType.body(context).copyWith(color: p.inkSecondary),
            prefixIcon: Icon(Icons.search, color: p.inkSecondary),
            filled: true,
            fillColor: p.bgInset,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
              borderSide: BorderSide(color: p.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
              borderSide: BorderSide(color: p.line),
            ),
          ),
          onChanged: (_) => setState(() {}),
        ),
      ),
      const SizedBox(height: 12),
      if (categories.isEmpty)
        VarlikBNote(s.catEmpty)
      else if (filtered.isEmpty)
        VarlikBNote(s.catNoMatch)
      else
        LifeCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              for (var i = 0; i < filtered.length; i++)
                _row(
                  context,
                  s,
                  filtered[i],
                  builtInIds,
                  i == filtered.length - 1,
                ),
            ],
          ),
        ),
      const SizedBox(height: 12),
      LifeCard(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: VarlikBRow(
          title: s.catArchiveRow,
          value: s.catArchivedCount(archivedCount),
          divider: false,
          onTap: () => context.push('/categories/archived'),
        ),
      ),
      const SizedBox(height: 12),
      LifeChatLink(label: s.chatAsk),
    ];

    return LifeScreenScaffold(
      title: l10n.categoriesTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: children,
      ),
    );
  }

  Widget _row(
    BuildContext context,
    LifeStrings s,
    Category c,
    Set<String> builtInIds,
    bool last,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final isBuiltIn = builtInIds.contains(c.id);
    final sub = [
      _typeLabel(l10n, c.valueType),
      if (c.unit.isNotEmpty) c.unit,
      if (!c.isActive) s.catStateArchived,
    ].join(' · ');
    return VarlikBRow(
      title: c.title,
      subtitle: sub,
      divider: !last,
      onTap: () => context.push('/categories/${c.id}'),
      trailing: isBuiltIn
          ? LifeChip(label: s.catBuiltIn)
          : Semantics(
              label: s.catSwitchLabel,
              child: Switch(
                value: c.isActive,
                activeThumbColor: LifePalette.of(context).accent,
                onChanged: (v) => _toggle(context, c, v),
              ),
            ),
    );
  }

  String _typeLabel(AppLocalizations l10n, CategoryValueType type) =>
      switch (type) {
        CategoryValueType.boolean => l10n.categoriesTypeShortBoolean,
        CategoryValueType.text => l10n.categoriesTypeText,
        CategoryValueType.scale => l10n.categoriesTypeShortScale,
        CategoryValueType.numeric => l10n.categoriesTypeShortNumeric,
      };
}
