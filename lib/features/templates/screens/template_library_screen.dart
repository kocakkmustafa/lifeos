import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/templates/data/template_registry.dart';
import 'package:lifeos/features/templates/data/template_l10n.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/templates/library` veya `/templates/library/<domain>` — hazır şablon
/// kütüphanesi.
///
/// Tüm domain'lerden 60+ uzman tarafından tasarlanmış şablon. Antrenman
/// programları, beslenme planları, alışkanlık çerçeveleri, meditasyon,
/// finans stratejileri, araç bakım takvimleri, hedef çerçeveleri.
class TemplateLibraryScreen extends StatefulWidget {
  /// Eğer belirli bir domain ile başlatılırsa filtreli açılır.
  final TemplateDomain? initialDomain;

  const TemplateLibraryScreen({super.key, this.initialDomain});

  @override
  State<TemplateLibraryScreen> createState() => _TemplateLibraryScreenState();
}

class _TemplateLibraryScreenState extends State<TemplateLibraryScreen> {
  TemplateDomain? _selectedDomain;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedDomain = widget.initialDomain;
  }

  @override
  Widget build(BuildContext context) {
    final templates = _filteredTemplates(context);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: _selectedDomain != null
            ? AppLocalizations.of(
                context,
              )!.templatesLibraryDomainHeader(_selectedDomain!.label)
            : AppLocalizations.of(context)!.templatesLibraryTitle,
      ),
      floatingAction: FloatingActionButton.extended(
        onPressed: () => context.push('/routines/new'),
        backgroundColor: LifePalette.of(context).accent,
        foregroundColor: LifePalette.of(context).bgPrimary,
        icon: const Icon(Icons.add, size: 18),
        label: Text(
          AppLocalizations.of(context)!.templatesScratchRoutine,
          style: LifeType.body(context).copyWith(
            color: LifePalette.of(context).bgPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        children: [
          // Hero header
          Text(
            AppLocalizations.of(context)!.templatesReadyHeading,
            style: LifeType.h1(context).copyWith(fontSize: 26),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(
              context,
            )!.templatesExpertDesignsTagline(TemplateRegistry.all.length),
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space5),

          // "Senin için öneri" entry → recommendation flow
          GestureDetector(
            onTap: () => context.push('/recommend'),
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
              decoration: BoxDecoration(
                color: LifePalette.of(context).accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                border: Border.all(
                  color: LifePalette.of(context).accent.withValues(alpha: 0.30),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_awesome_outlined,
                    size: 18,
                    color: LifePalette.of(context).accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.templatesRecommendCta,
                      style: LifeType.caption(context),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: LifePalette.of(context).accent,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: LifeTokens.space5),

          // Search
          TextField(
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.templatesSearchHint,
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
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
            style: LifeType.body(context),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
          const SizedBox(height: LifeTokens.space4),

          // Domain filter chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _domainChip(
                null,
                AppLocalizations.of(context)!.templatesDomainAll,
              ),
              for (final domain in TemplateDomain.values)
                _domainChip(domain, TemplateL10n.domainLabel(context, domain)),
            ],
          ),
          const SizedBox(height: LifeTokens.space5),

          // Results header
          Text(
            AppLocalizations.of(context)!.templatesCount(templates.length),
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),

          // Template list
          if (templates.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off,
                      color: LifePalette.of(context).inkTertiary,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppLocalizations.of(context)!.templatesNoMatch,
                      style: LifeType.body(
                        context,
                      ).copyWith(color: LifePalette.of(context).inkTertiary),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final t in templates) _templateCard(context, t),
        ],
      ),
    );
  }

  Widget _domainChip(TemplateDomain? domain, String label) {
    final isSelected = _selectedDomain == domain;
    return InkWell(
      onTap: () => setState(() => _selectedDomain = domain),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? LifePalette.of(context).inkPrimary
              : LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? LifePalette.of(context).inkPrimary
                : LifePalette.of(context).line,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (domain != null)
              Icon(
                domain.icon,
                size: 14,
                color: isSelected
                    ? LifePalette.of(context).bgPrimary
                    : LifePalette.of(context).inkSecondary,
              ),
            if (domain != null) const SizedBox(width: 6),
            Text(
              label,
              style: LifeType.caption(context).copyWith(
                fontSize: 12,
                color: isSelected
                    ? LifePalette.of(context).bgPrimary
                    : LifePalette.of(context).inkSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _templateCard(BuildContext context, PresetTemplate t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => context.push('/templates/preview/${t.id}'),
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: LifePalette.of(context).bgInset,
            borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
            border: Border.all(color: LifePalette.of(context).line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(t.icon, size: 18, color: LifePalette.of(context).accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      TemplateL10n.title(context, t),
                      style: LifeType.body(
                        context,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  _difficultyBadge(context, t.difficulty),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                TemplateL10n.subtitle(context, t),
                style: LifeType.caption(context),
              ),
              if (t.duration != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 12,
                      color: LifePalette.of(context).inkTertiary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      TemplateL10n.duration(context, t)!,
                      style: LifeType.caption(context).copyWith(fontSize: 11),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.format_list_bulleted,
                      size: 12,
                      color: LifePalette.of(context).inkTertiary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      AppLocalizations.of(
                        context,
                      )!.templatesStepsCount(t.items.length),
                      style: LifeType.caption(context).copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _difficultyBadge(BuildContext context, TemplateDifficulty d) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: d.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        TemplateL10n.difficultyLabel(context, d),
        style: LifeType.caption(
          context,
        ).copyWith(fontSize: 10, color: d.color, fontWeight: FontWeight.w600),
      ),
    );
  }

  List<PresetTemplate> _filteredTemplates(BuildContext context) {
    var list = _selectedDomain == null
        ? TemplateRegistry.all
        : TemplateRegistry.byDomain(_selectedDomain!);

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      bool matches(PresetTemplate t) {
        // Match against both the localized and the raw (Turkish) text so
        // search works regardless of the user's active locale.
        final localizedTitle = TemplateL10n.title(context, t).toLowerCase();
        final localizedSubtitle = TemplateL10n.subtitle(
          context,
          t,
        ).toLowerCase();
        return localizedTitle.contains(q) ||
            localizedSubtitle.contains(q) ||
            t.title.toLowerCase().contains(q) ||
            t.subtitle.toLowerCase().contains(q) ||
            t.description.toLowerCase().contains(q);
      }

      list = list.where(matches).toList();
    }

    return list;
  }
}
