import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/templates/data/template_registry.dart';
import 'package:lifeos/features/templates/data/template_l10n.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

/// `/templates/play/:id` — step-by-step guided walk-through of a template's
/// items (a calmer, Routinery-style "do it now" experience). Advance is manual
/// — item durations aren't structured, so a per-step countdown would be
/// guesswork — and finishing offers to add the template as a routine.
class TemplatePlayerScreen extends ConsumerStatefulWidget {
  final String templateId;
  const TemplatePlayerScreen({super.key, required this.templateId});

  @override
  ConsumerState<TemplatePlayerScreen> createState() =>
      _TemplatePlayerScreenState();
}

class _TemplatePlayerScreenState extends ConsumerState<TemplatePlayerScreen> {
  int _step = 0;
  bool _adding = false;

  @override
  Widget build(BuildContext context) {
    final t = TemplateRegistry.byId(widget.templateId);
    if (t == null || t.items.isEmpty) {
      return LifePageScaffold(
        topBar: LifeTopBar(
          leftLabel: AppLocalizations.of(context)!.templatesPlayerTitle,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              t == null
                  ? AppLocalizations.of(context)!.templatesNotFoundTitle
                  : AppLocalizations.of(context)!.templatesNoSteps,
              style: LifeType.body(context),
            ),
          ),
        ),
      );
    }

    final items = t.items;
    final item = items[_step];
    final isLast = _step == items.length - 1;

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.templatesPlayerProgress(
          TemplateL10n.title(context, t),
          _step + 1,
          items.length,
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_step + 1) / items.length,
              minHeight: 6,
              backgroundColor: LifePalette.of(context).bgInset,
              color: LifePalette.of(context).accent,
            ),
          ),
          const SizedBox(height: LifeTokens.space6),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: LifePalette.of(context).bgInset,
              borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
              border: Border.all(color: LifePalette.of(context).line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.templatesStepNumber(_step + 1),
                  style: LifeType.sectionLabel(
                    context,
                  ).copyWith(color: LifePalette.of(context).accent),
                ),
                const SizedBox(height: 8),
                Text(
                  TemplateL10n.resolve(
                    context,
                    t.id,
                    'item.$_step.name',
                    item.name,
                  ),
                  style: LifeType.h2(context).copyWith(fontSize: 22),
                ),
                if (item.detail != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    TemplateL10n.resolve(
                      context,
                      t.id,
                      'item.$_step.detail',
                      item.detail!,
                    ),
                    style: LifeType.body(context).copyWith(height: 1.5),
                  ),
                ],
                if (item.note != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('💡 '),
                      Expanded(
                        child: Text(
                          TemplateL10n.resolve(
                            context,
                            t.id,
                            'item.$_step.note',
                            item.note!,
                          ),
                          style: LifeType.caption(
                            context,
                          ).copyWith(fontStyle: FontStyle.italic, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: LifeTokens.space6),
          Row(
            children: [
              if (_step > 0) ...[
                OutlinedButton(
                  onPressed: () => setState(() => _step--),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: LifePalette.of(context).inkPrimary,
                    side: BorderSide(color: LifePalette.of(context).line),
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 18,
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.templatesBack,
                    style: LifeType.body(context),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: ElevatedButton(
                  onPressed: _adding
                      ? null
                      : () => isLast ? _finish(t) : setState(() => _step++),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LifePalette.of(context).accent,
                    foregroundColor: LifePalette.of(context).bgPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _adding
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          isLast
                              ? AppLocalizations.of(
                                  context,
                                )!.templatesFinishAddRoutine
                              : AppLocalizations.of(context)!.templatesNextStep,
                          style: LifeType.body(context).copyWith(
                            color: LifePalette.of(context).bgPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _finish(PresetTemplate t) async {
    setState(() => _adding = true);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final l10n = AppLocalizations.of(context)!;
    final localizedTitle = TemplateL10n.title(context, t);
    try {
      await ref.read(routineRepositoryProvider).createFromTemplate(t);
    } catch (e, st) {
      if (!mounted) return;
      setState(() => _adding = false);
      messenger.showSnackBar(
        failureSnackBar(
          context,
          appFailureFrom(e, st),
          backgroundColor: LifePalette.of(context).danger,
          matter: (Matter.templateAdd, t.id),
        ),
      );
      return;
    }
    if (!mounted) return;
    messenger.settle((Matter.templateAdd, t.id));
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(l10n.templatesAddedToList(localizedTitle)),
      ),
    );
    router.go('/routines');
  }
}
