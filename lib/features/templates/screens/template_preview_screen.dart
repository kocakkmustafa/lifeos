import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/templates/data/template_registry.dart';
import 'package:lifeos/features/templates/data/template_l10n.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

/// `/templates/preview/:id` — şablonun detaylı önizlemesi.
///
/// Şablonun ne olduğunu, neden önerildiğini (rationale + kaynaklar),
/// içindeki tüm öğeleri gösterir. "Kullan" butonu ile kullanıcının
/// kendi takvimi/programına ekler — [RoutineRepository.createFromTemplate]
/// üzerinden canonical `Routines` Drift tablosuna gerçek yazma yapar.
class TemplatePreviewScreen extends ConsumerWidget {
  final String templateId;

  const TemplatePreviewScreen({super.key, required this.templateId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final template = TemplateRegistry.byId(templateId);

    if (template == null) {
      return LifePageScaffold(
        topBar: LifeTopBar(
          leftLabel: AppLocalizations.of(context)!.templatesNotFoundTitle,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.search_off,
                  color: LifePalette.of(context).inkTertiary,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)!.templatesNotFoundHeading,
                  style: LifeType.h2(context),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!.templatesIdLabel(templateId),
                  style: LifeType.caption(context),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Kaldırılan şablon yalnız okunur; rozet ve "kullan" düğmeleri gösterilmez.
    final retired = TemplateRegistry.isRetired(template.id);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.templatesDomainTitle(
          TemplateL10n.domainLabel(context, template.domain),
        ),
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
                  color: LifePalette.of(context).accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  template.icon,
                  color: LifePalette.of(context).accent,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      TemplateL10n.title(context, template),
                      style: LifeType.h2(context).copyWith(fontSize: 20),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      TemplateL10n.subtitle(context, template),
                      style: LifeType.caption(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: LifeTokens.space5),

          // Metadata chips
          if (!retired) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _metaChip(
                  context,
                  Icons.flag,
                  TemplateL10n.difficultyLabel(context, template.difficulty),
                  (LifePalette.of(context).isDark
                      ? switch (template.difficulty) {
                          TemplateDifficulty.beginner => LifePalette.of(
                            context,
                          ).success,
                          TemplateDifficulty.intermediate => LifePalette.of(
                            context,
                          ).warning,
                          TemplateDifficulty.advanced => LifePalette.of(
                            context,
                          ).accent,
                          TemplateDifficulty.expert => LifePalette.of(
                            context,
                          ).danger,
                        }
                      : template.difficulty.color),
                ),
                if (template.duration != null)
                  _metaChip(
                    context,
                    Icons.schedule,
                    TemplateL10n.duration(context, template)!,
                    LifePalette.of(context).inkSecondary,
                  ),
                _metaChip(
                  context,
                  Icons.format_list_bulleted,
                  AppLocalizations.of(
                    context,
                  )!.templatesItemsCount(template.items.length),
                  LifePalette.of(context).inkSecondary,
                ),
              ],
            ),
            const SizedBox(height: LifeTokens.space5),
          ],

          // Description
          Text(
            AppLocalizations.of(context)!.templatesSectionDescription,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 8),
          Text(
            TemplateL10n.resolve(
              context,
              template.id,
              'description',
              template.description,
            ),
            style: LifeType.body(context),
          ),
          const SizedBox(height: LifeTokens.space5),

          // Rationale — "Neden bu öneriliyor"
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: LifePalette.of(context).accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
              border: Border.all(
                color: LifePalette.of(context).accent.withValues(alpha: 0.25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 14,
                      color: LifePalette.of(context).accent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      AppLocalizations.of(context)!.templatesSectionWhy,
                      style: LifeType.sectionLabel(
                        context,
                      ).copyWith(color: LifePalette.of(context).accent),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  TemplateL10n.resolve(
                    context,
                    template.id,
                    'rationale',
                    template.rationale,
                  ),
                  style: LifeType.body(
                    context,
                  ).copyWith(fontStyle: FontStyle.italic, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: LifeTokens.space5),

          // Bilimsel dayanak — yalnızca kanıt kartı varsa gösterilir
          if (template.evidence != null) ...[
            _EvidenceSection(
              templateId: template.id,
              evidence: template.evidence!,
            ),
            const SizedBox(height: LifeTokens.space5),
          ],

          // Items list
          if (template.items.isNotEmpty) ...[
            Text(
              AppLocalizations.of(context)!.templatesSectionContents,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < template.items.length; i++)
              _itemRow(context, template.id, i, template.items[i]),
            const SizedBox(height: LifeTokens.space5),
          ],

          // Use template CTA
          if (!retired) ...[
            ElevatedButton(
              onPressed: () => _useTemplate(context, ref, template),
              style: ElevatedButton.styleFrom(
                backgroundColor: LifePalette.of(context).accent,
                foregroundColor: LifePalette.of(context).bgPrimary,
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
                    AppLocalizations.of(context)!.templatesUseCta,
                    style: LifeType.body(context).copyWith(
                      color: LifePalette.of(context).bgPrimary,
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
                foregroundColor: LifePalette.of(context).inkPrimary,
                side: BorderSide(color: LifePalette.of(context).line),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                AppLocalizations.of(context)!.templatesCustomizeFirst,
                style: LifeType.body(context),
              ),
            ),
          ],
          if (template.items.isNotEmpty) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => context.push('/templates/play/${template.id}'),
              icon: const Icon(Icons.play_circle_outline, size: 18),
              label: Text(
                AppLocalizations.of(context)!.templatesStartStepByStep,
                style: LifeType.body(context),
              ),
              style: TextButton.styleFrom(
                foregroundColor: LifePalette.of(context).accent,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _metaChip(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
  ) {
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
            style: LifeType.caption(
              context,
            ).copyWith(fontSize: 11, color: color, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _itemRow(
    BuildContext context,
    String templateId,
    int index,
    TemplateItem item,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: LifePalette.of(context).line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: LifePalette.of(context).bgPrimary,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: LifePalette.of(context).line),
              ),
              child: Text(
                '${index + 1}',
                style: LifeType.caption(
                  context,
                ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    TemplateL10n.resolve(
                      context,
                      templateId,
                      'item.$index.name',
                      item.name,
                    ),
                    style: LifeType.body(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  if (item.detail != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      TemplateL10n.resolve(
                        context,
                        templateId,
                        'item.$index.detail',
                        item.detail!,
                      ),
                      style: LifeType.caption(context),
                    ),
                  ],
                  if (item.note != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '💡 ${TemplateL10n.resolve(context, templateId, 'item.$index.note', item.note!)}',
                      style: LifeType.caption(context).copyWith(
                        fontStyle: FontStyle.italic,
                        color: LifePalette.of(context).inkTertiary,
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

  Future<void> _useTemplate(
    BuildContext context,
    WidgetRef ref,
    PresetTemplate t,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final localizedTitle = TemplateL10n.title(context, t);
    final failureColor = LifePalette.of(context).danger;
    try {
      await ref.read(routineRepositoryProvider).createFromTemplate(t);
      // Schedule + reminder + tracker auto-link will follow in faz 1.1
      // (see ~/.claude/projects/.../memory/project-lifeos-routines-faz1.md).
    } catch (e, st) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        failureSnackBar(
          context,
          appFailureFrom(e, st),
          backgroundColor: failureColor,
          matter: (Matter.templateAdd, t.id),
        ),
      );
      return;
    }

    messenger.settle((Matter.templateAdd, t.id));
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(l10n.templatesAddedToList(localizedTitle)),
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
        content: Text(
          AppLocalizations.of(
            context,
          )!.templatesCustomizeSoon(TemplateL10n.title(context, t)),
        ),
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
        return '/assets';
      case TemplateDomain.goal:
        return '/life/goals/new';
    }
  }
}

/// Şablonun bilimsel dayanağını gösteren genişleyebilir kart.
///
/// Başlıkta genel kanıt seviyesi rozeti; açıldığında her kaynak (dokununca
/// açılır), metodolojik sınır (caveat) ve varsa kırmızı güvenlik uyarısı.
class _EvidenceSection extends StatefulWidget {
  final String templateId;
  final EvidenceCard evidence;
  const _EvidenceSection({required this.templateId, required this.evidence});

  @override
  State<_EvidenceSection> createState() => _EvidenceSectionState();
}

class _EvidenceSectionState extends State<_EvidenceSection> {
  bool _expanded = false;

  static Color _levelColor(BuildContext context, EvidenceLevel level) {
    switch (level) {
      case EvidenceLevel.metaAnalysis:
      case EvidenceLevel.systematicReview:
      case EvidenceLevel.rct:
        return LifePalette.of(context).success;
      case EvidenceLevel.cohort:
      case EvidenceLevel.expertConsensus:
        return LifePalette.of(context).warning;
      case EvidenceLevel.preliminary:
        return LifePalette.of(context).inkTertiary;
    }
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Kaynak açılamadı — sessizce yut, akışı bozma.
    }
  }

  @override
  Widget build(BuildContext context) {
    final ev = widget.evidence;
    final levelColor = _levelColor(context, ev.level);
    return Container(
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık — dokununca aç/kapa
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.science_outlined,
                    size: 14,
                    color: LifePalette.of(context).inkSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    AppLocalizations.of(context)!.templatesSectionEvidence,
                    style: LifeType.sectionLabel(context),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: levelColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      TemplateL10n.evidenceLevelLabel(context, ev.level),
                      style: LifeType.caption(context).copyWith(
                        fontSize: 10,
                        color: levelColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                    color: LifePalette.of(context).inkTertiary,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: Text(
                TemplateL10n.evidenceLevelDescription(context, ev.level),
                style: LifeType.caption(context).copyWith(
                  fontSize: 11,
                  color: LifePalette.of(context).inkSecondary,
                ),
              ),
            ),
            for (var ci = 0; ci < ev.citations.length; ci++)
              Builder(
                builder: (context) {
                  final c = ev.citations[ci];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                    child: GestureDetector(
                      onTap: c.url == null ? null : () => _open(c.url!),
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(top: 6, right: 8),
                            decoration: BoxDecoration(
                              color: _levelColor(context, c.level),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        c.source,
                                        style: LifeType.body(context).copyWith(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          decoration: c.url != null
                                              ? TextDecoration.underline
                                              : null,
                                          decorationColor: LifePalette.of(
                                            context,
                                          ).accent,
                                        ),
                                      ),
                                    ),
                                    if (c.url != null) ...[
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.open_in_new,
                                        size: 12,
                                        color: LifePalette.of(context).accent,
                                      ),
                                    ],
                                  ],
                                ),
                                if (c.finding != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    TemplateL10n.resolve(
                                      context,
                                      widget.templateId,
                                      'citation.$ci.finding',
                                      c.finding!,
                                    ),
                                    style: LifeType.caption(
                                      context,
                                    ).copyWith(fontSize: 11),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            if (ev.caveat != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 13,
                      color: LifePalette.of(context).inkTertiary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        TemplateL10n.resolve(
                          context,
                          widget.templateId,
                          'evidence.caveat',
                          ev.caveat!,
                        ),
                        style: LifeType.caption(context).copyWith(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: LifePalette.of(context).inkTertiary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (ev.safety != null)
              Container(
                margin: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: LifePalette.of(context).danger.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: LifePalette.of(
                      context,
                    ).danger.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.health_and_safety_outlined,
                      size: 14,
                      color: LifePalette.of(context).danger,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        TemplateL10n.resolve(
                          context,
                          widget.templateId,
                          'evidence.safety',
                          ev.safety!,
                        ),
                        style: LifeType.caption(context).copyWith(
                          fontSize: 11,
                          color: LifePalette.of(context).danger,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
