import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/templates/data/template_registry.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/templates/preview/:id` — şablonun detaylı önizlemesi.
///
/// Şablonun ne olduğunu, neden önerildiğini (rationale + kaynaklar),
/// içindeki tüm öğeleri gösterir. "Kullan" butonu ile kullanıcının
/// kendi takvimi/programına ekler.
class TemplatePreviewScreen extends StatelessWidget {
  final String templateId;

  const TemplatePreviewScreen({super.key, required this.templateId});

  @override
  Widget build(BuildContext context) {
    final template = TemplateRegistry.byId(templateId);

    if (template == null) {
      return LifePageScaffold(
        topBar: const LifeTopBar(leftLabel: 'Şablon bulunamadı'),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.search_off,
                    color: LifeTokens.inkTertiary, size: 48),
                const SizedBox(height: 16),
                Text(
                  'Bu şablon mevcut değil',
                  style: LifeType.h2(context),
                ),
                const SizedBox(height: 8),
                Text(
                  'ID: $templateId',
                  style: LifeType.caption(context),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: '${template.domain.label} · Şablon',
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          // Hero
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: LifeTokens.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(template.icon,
                    color: LifeTokens.accent, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.title,
                      style: LifeType.h2(context).copyWith(fontSize: 20),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      template.subtitle,
                      style: LifeType.caption(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: LifeTokens.space5),

          // Metadata chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _metaChip(context, Icons.flag,
                  template.difficulty.label, template.difficulty.color),
              if (template.duration != null)
                _metaChip(context, Icons.schedule, template.duration!,
                    LifeTokens.inkSecondary),
              _metaChip(context, Icons.format_list_bulleted,
                  '${template.items.length} öğe', LifeTokens.inkSecondary),
            ],
          ),
          const SizedBox(height: LifeTokens.space5),

          // Description
          Text('AÇIKLAMA', style: LifeType.sectionLabel(context)),
          const SizedBox(height: 8),
          Text(
            template.description,
            style: LifeType.body(context),
          ),
          const SizedBox(height: LifeTokens.space5),

          // Rationale — "Neden bu öneriliyor"
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: LifeTokens.accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
              border: Border.all(
                  color: LifeTokens.accent.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb_outline,
                        size: 14, color: LifeTokens.accent),
                    const SizedBox(width: 6),
                    Text(
                      'NEDEN BU?',
                      style: LifeType.sectionLabel(context).copyWith(
                        color: LifeTokens.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  template.rationale,
                  style: LifeType.body(context).copyWith(
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: LifeTokens.space5),

          // Items list
          if (template.items.isNotEmpty) ...[
            Text('İÇİNDEKİLER', style: LifeType.sectionLabel(context)),
            const SizedBox(height: 8),
            for (var i = 0; i < template.items.length; i++)
              _itemRow(context, i + 1, template.items[i]),
            const SizedBox(height: LifeTokens.space5),
          ],

          // Use template CTA
          ElevatedButton(
            onPressed: () => _useTemplate(context, template),
            style: ElevatedButton.styleFrom(
              backgroundColor: LifeTokens.accent,
              foregroundColor: LifeTokens.bgPrimary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Bu Şablonu Kullan',
                  style: LifeType.body(context).copyWith(
                    color: LifeTokens.bgPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => _customizeTemplate(context, template),
            style: OutlinedButton.styleFrom(
              foregroundColor: LifeTokens.inkPrimary,
              side: const BorderSide(color: LifeTokens.line),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Önce özelleştir',
              style: LifeType.body(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaChip(
      BuildContext context, IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: LifeType.caption(context).copyWith(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemRow(BuildContext context, int index, TemplateItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: LifeTokens.line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: LifeTokens.bgPrimary,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: LifeTokens.line),
              ),
              child: Text(
                '$index',
                style: LifeType.caption(context).copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: LifeType.body(context).copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  if (item.detail != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.detail!,
                      style: LifeType.caption(context),
                    ),
                  ],
                  if (item.note != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '💡 ${item.note!}',
                      style: LifeType.caption(context).copyWith(
                        fontStyle: FontStyle.italic,
                        color: LifeTokens.inkTertiary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _useTemplate(BuildContext context, PresetTemplate t) {
    // TODO(faz1-routines): Persist the routine to the canonical `Routines`
    // Drift table via a RoutineRepository, with schedule + tracker auto-link
    // derived from `t.metadata`. See ~/.claude/projects/.../memory for the
    // full Faz 1 plan (RoutineType sealed union, Smart Routine Builder UI).
    // For now we route the user into the domain so they see the relevant
    // surface immediately and the success state is honest, not a fake save.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('"${t.title}" — ${t.domain.label} sayfasına yönlendiriliyorsun'),
        duration: const Duration(milliseconds: 2200),
      ),
    );

    final route = _domainEntryRoute(t.domain);
    if (route != null) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (context.mounted) {
          context.go(route);
        }
      });
    }
  }

  void _customizeTemplate(BuildContext context, PresetTemplate t) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${t.title}" özelleştirme yakında'),
      ),
    );
  }

  /// Şablonu uygulamak için ilgili domain ana ekranı.
  String? _domainEntryRoute(TemplateDomain domain) {
    switch (domain) {
      case TemplateDomain.workout:
      case TemplateDomain.cardio:
        return '/health/workout';
      case TemplateDomain.nutrition:
        return '/health/nutrition';
      case TemplateDomain.supplement:
        return '/health/medications';
      case TemplateDomain.habit:
        return '/life/habits';
      case TemplateDomain.meditation:
        return '/life/meditation';
      case TemplateDomain.breathing:
        return '/life/breathing';
      case TemplateDomain.gratitude:
        return '/life/gratitude';
      case TemplateDomain.study:
      case TemplateDomain.pomodoro:
        return '/education/pomodoro';
      case TemplateDomain.budget:
        return '/finance/budget';
      case TemplateDomain.investment:
        return '/finance/portfolio';
      case TemplateDomain.debt:
        return '/finance/goals';
      case TemplateDomain.vehicle:
        return '/vehicle';
      case TemplateDomain.goal:
        return '/life/goals/new';
    }
  }
}
