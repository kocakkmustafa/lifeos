/// L2-224a — a personal experiment of one person, on the insights screen.
/// The person picks a thing they record and a thing they measure, reads
/// what the experiment does and agrees; only then is it kept. From the
/// start day the outcome of the days with a record of the condition stands
/// beside the days without, each number computed on the phone from the
/// records it names and shown with its sources. No cause, no "better" or
/// "worse", no medical step, no action. Stopping keeps nothing of it.
/// Nothing leaves the phone.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/decision_providers.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/decisions/afford_check.dart' show AffordFigure;
import 'package:lifeos/core/decisions/experiment.dart';
import 'package:lifeos/core/decisions/money_text.dart';
import 'package:lifeos/core/search/period_answer.dart' show periodDayKey;
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/decisions/decision_clock.dart';
import 'package:lifeos/features/decisions/decision_labels.dart';
import 'package:lifeos/features/decisions/decision_sources.dart';
import 'package:lifeos/features/search/records/record_search_providers.dart'
    show searchAreasOnProvider, searchOwnerProvider;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// The experiment of the owner; read again for every owner, erasure and
/// restore.
final experimentPlanProvider = Provider.autoDispose<ExperimentPlan?>((ref) {
  ref.watch(searchOwnerProvider);
  return ref
      .watch(experimentStoreProvider)
      .current(scope: ScopeService.currentScope());
});

/// The two sides of the experiment, rebuilt for every owner, erasure,
/// restore, change of the areas or of the plan, and saved record.
final experimentViewProvider = FutureProvider.autoDispose<ExperimentView?>((
  ref,
) async {
  ref.watch(appDayProvider);
  final owner = ref.watch(searchOwnerProvider).owner;
  final plan = ref.watch(experimentPlanProvider);
  if (plan == null) return null;
  final mask = await ref.watch(searchAreasOnProvider.future);
  ref.watch(appRefreshProvider);
  final now = ref.watch(decisionClockProvider)();
  return buildExperiment(
    ref.watch(searchIndexProvider),
    plan: plan,
    owner: owner,
    enabledMask: mask,
    now: now,
  );
});

class ExperimentCard extends ConsumerWidget {
  const ExperimentCard({super.key});

  /// Runs [change] for the owner that was current when the person tapped;
  /// another owner, an erasure or a restore in between keeps nothing.
  Future<void> _keep(
    BuildContext context,
    WidgetRef ref,
    String scope,
    Object owner,
    Future<void> Function(String scope) change,
  ) async {
    if (ScopeService.currentScope() != scope ||
        ref.read(searchOwnerProvider) != owner) {
      return;
    }
    try {
      await change(scope);
    } catch (_) {
      // A closed box: nothing is kept, the old state stays.
    }
    if (context.mounted) ref.invalidate(experimentPlanProvider);
  }

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final scope = ScopeService.currentScope();
    final owner = ref.read(searchOwnerProvider);
    final picked = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const _StartDialog(),
    );
    if (picked == null || !context.mounted) return;
    final today = ref.read(decisionClockProvider)().toLocal();
    final plan = ExperimentPlan(
      condition: picked.$1,
      outcome: picked.$2,
      startDay: periodDayKey(today),
    );
    await _keep(
      context,
      ref,
      scope,
      owner,
      (s) => ref.read(experimentStoreProvider).start(plan, scope: s),
    );
  }

  Future<void> _stop(BuildContext context, WidgetRef ref) => _keep(
    context,
    ref,
    ScopeService.currentScope(),
    ref.read(searchOwnerProvider),
    (s) => ref.read(experimentStoreProvider).stop(scope: s),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final plan = ref.watch(experimentPlanProvider);
    final view = ref.watch(experimentViewProvider);
    return LifeCard(
      key: const ValueKey('experiment'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.experimentTitle, style: LifeType.cardTitle(context)),
          const SizedBox(height: LifeTokens.space2),
          if (plan == null) ...[
            Text(
              l.experimentIntro,
              key: const ValueKey('experiment-none'),
              style: LifeType.caption(context),
            ),
            TextButton(
              key: const ValueKey('experiment-start'),
              onPressed: () => _start(context, ref),
              child: Text(l.experimentStart),
            ),
          ] else ...[
            switch (view) {
              AsyncData(:final value?) => _Sides(plan: plan, view: value),
              AsyncData() => Text(
                l.experimentNothing,
                style: LifeType.body(context),
              ),
              AsyncError() => Text(
                l.decisionNotWhole,
                style: LifeType.body(context),
              ),
              _ => const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            },
            const SizedBox(height: LifeTokens.space2),
            Text(
              l.experimentNoCause,
              key: const ValueKey('experiment-no-cause'),
              style: LifeType.caption(context),
            ),
            TextButton(
              key: const ValueKey('experiment-stop'),
              onPressed: () => _stop(context, ref),
              child: Text(l.experimentStop),
            ),
          ],
        ],
      ),
    );
  }
}

class _Sides extends StatelessWidget {
  const _Sides({required this.plan, required this.view});

  final ExperimentPlan plan;
  final ExperimentView view;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final condition = decisionGoalLabel(l, plan.condition);
    final outcome = decisionGoalLabel(l, plan.outcome);
    if (!view.whole) {
      return Text(
        l.decisionNotWhole,
        key: const ValueKey('experiment-not-whole'),
        style: LifeType.body(context),
      );
    }
    if (!view.started) {
      return Text(
        l.experimentTooEarly,
        key: const ValueKey('experiment-too-early'),
        style: LifeType.body(context),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (key, title, figure) in [
          ('with', l.experimentDaysWith(condition), view.withCondition),
          (
            'without',
            l.experimentDaysWithout(condition),
            view.withoutCondition,
          ),
        ]) ...[
          Text(
            title,
            key: ValueKey('experiment-$key'),
            style: LifeType.label(context),
          ),
          if (_line(l, outcome, figure) case (final text, final f))
            DecisionSources(
              title: text,
              sources: [
                for (final (i, hit) in f.sources.indexed)
                  (hit, numberText(f.proved.values[i], l.localeName)),
              ],
            )
          else
            Text(l.experimentNothing, style: LifeType.body(context)),
        ],
      ],
    );
  }

  static (String, AffordFigure)? _line(
    AppLocalizations l,
    String label,
    ExperimentSide? side,
  ) {
    if (side == null) return null;
    return (
      l.periodAiAverage(label, numberText(side.value, l.localeName)),
      side.figure,
    );
  }
}

class _StartDialog extends StatefulWidget {
  const _StartDialog();

  @override
  State<_StartDialog> createState() => _StartDialogState();
}

class _StartDialogState extends State<_StartDialog> {
  String? _condition;
  String? _outcome;
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = MaterialLocalizations.of(context);
    final ready =
        _agreed &&
        _condition != null &&
        _outcome != null &&
        _condition != _outcome;
    DropdownButtonFormField<String> pick(
      String key,
      String label,
      String? value,
      ValueChanged<String?> onChanged,
    ) => DropdownButtonFormField<String>(
      key: ValueKey(key),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final g in kExperimentMetrics)
          DropdownMenuItem(
            key: ValueKey('$key-$g'),
            value: g,
            child: Text(decisionGoalLabel(l, g)),
          ),
      ],
      onChanged: onChanged,
    );
    return AlertDialog(
      title: Text(l.experimentStart),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            pick(
              'experiment-condition',
              l.experimentConditionLabel,
              _condition,
              (v) => setState(() => _condition = v),
            ),
            pick(
              'experiment-outcome',
              l.experimentOutcomeLabel,
              _outcome,
              (v) => setState(() => _outcome = v),
            ),
            const SizedBox(height: LifeTokens.space3),
            Text(l.experimentConsent, style: LifeType.caption(context)),
            CheckboxListTile(
              key: const ValueKey('experiment-agree'),
              contentPadding: EdgeInsets.zero,
              value: _agreed,
              title: Text(l.experimentAgree),
              onChanged: (on) => setState(() => _agreed = on == true),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(m.cancelButtonLabel),
        ),
        TextButton(
          key: const ValueKey('experiment-begin'),
          onPressed: ready
              ? () => Navigator.of(context).pop((_condition!, _outcome!))
              : null,
          child: Text(l.experimentStart),
        ),
      ],
    );
  }
}
