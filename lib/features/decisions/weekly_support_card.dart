/// L2-224d — weekly support for the goals the person chose, on the weekly
/// screen. For each chosen goal the last two full weeks stand side by side,
/// each number computed on the phone from the records it names and shown
/// with its sources one by one. No target, no "better" or "worse", no
/// medical or financial step, no action: the person reads and decides.
/// Nothing leaves the phone.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/app/di/decision_providers.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/decisions/money_text.dart';
import 'package:lifeos/core/decisions/weekly_support.dart';
import 'package:lifeos/core/search/sourced_answer.dart';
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

/// The goals the owner chose; read again for every owner, erasure and
/// restore.
final weeklyGoalsProvider = Provider.autoDispose<List<String>>((ref) {
  ref.watch(searchOwnerProvider);
  return ref
      .watch(weeklyGoalStoreProvider)
      .chosen(scope: ScopeService.currentScope());
});

/// The two weeks of each chosen goal, rebuilt for every owner, erasure,
/// restore, change of the areas or of the goals, and saved record.
final weeklySupportProvider = FutureProvider.autoDispose<List<WeeklyGoalView>>((
  ref,
) async {
  ref.watch(appDayProvider);
  final owner = ref.watch(searchOwnerProvider).owner;
  final goals = ref.watch(weeklyGoalsProvider);
  final mask = await ref.watch(searchAreasOnProvider.future);
  ref.watch(appRefreshProvider);
  final now = ref.watch(decisionClockProvider)();
  return buildWeeklySupport(
    ref.watch(searchIndexProvider),
    goals: goals,
    owner: owner,
    enabledMask: mask,
    now: now,
  );
});

class WeeklySupportCard extends ConsumerWidget {
  const WeeklySupportCard({super.key});

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    List<String> chosen,
  ) async {
    final scope = ScopeService.currentScope();
    final owner = ref.read(searchOwnerProvider);
    final picked = await showDialog<List<String>>(
      context: context,
      builder: (_) => _ChooseDialog(chosen: chosen),
    );
    if (picked == null || !context.mounted) return;
    // Another owner, an erasure or a restore while the dialog was open: the
    // choice belongs to the old state and is not kept.
    if (ScopeService.currentScope() != scope ||
        ref.read(searchOwnerProvider) != owner) {
      return;
    }
    try {
      await ref.read(weeklyGoalStoreProvider).choose(picked, scope: scope);
    } catch (_) {
      // A closed box: nothing is kept, the old choice stays.
    }
    if (context.mounted) ref.invalidate(weeklyGoalsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final chosen = ref.watch(weeklyGoalsProvider);
    final view = ref.watch(weeklySupportProvider);
    return LifeCard(
      key: const ValueKey('weekly-support'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.weeklySupportTitle, style: LifeType.cardTitle(context)),
          const SizedBox(height: LifeTokens.space2),
          Text(l.weeklySupportIntro, style: LifeType.caption(context)),
          const SizedBox(height: LifeTokens.space3),
          if (chosen.isEmpty)
            Text(
              l.weeklySupportNoneChosen,
              key: const ValueKey('weekly-support-none'),
              style: LifeType.body(context),
            )
          else
            switch (view) {
              AsyncData(:final value) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final g in value) _Goal(view: g)],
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
          TextButton(
            key: const ValueKey('weekly-support-choose'),
            onPressed: () => _choose(context, ref, chosen),
            child: Text(l.weeklySupportChoose),
          ),
        ],
      ),
    );
  }
}

class _Goal extends StatelessWidget {
  const _Goal({required this.view});

  final WeeklyGoalView view;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = l.localeName;
    final label = decisionGoalLabel(l, view.goal);
    String day(int d) => DateFormat.MMMd(
      locale,
    ).format(DateTime(d ~/ 10000, d ~/ 100 % 100, d % 100));
    return Padding(
      key: ValueKey('weekly-goal-${view.goal}'),
      padding: const EdgeInsets.only(bottom: LifeTokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: LifeType.label(context)),
          for (final week in view.weeks) ...[
            Text(
              l.weeklyRangeLabel(day(week.fromDay), day(week.toDay)),
              style: LifeType.caption(context),
            ),
            if (!week.whole)
              Text(l.decisionNotWhole, style: LifeType.body(context))
            else if (week.figures.isEmpty)
              Text(l.weeklySupportNothing, style: LifeType.body(context))
            else
              for (final f in week.figures)
                if (_line(l, label, f.proved) case final String text)
                  DecisionSources(
                    title: text,
                    sources: [
                      for (final (i, hit) in f.figure.sources.indexed)
                        (hit, _value(f.proved, f.proved.values[i], locale)),
                    ],
                  ),
          ],
        ],
      ),
    );
  }

  static String? _value(ProvedFigure f, num value, String locale) {
    if (f.field == kMoneyField) {
      final currency = f.currency;
      return currency == null ? null : moneyText(value, currency, locale);
    }
    return numberText(value, locale);
  }

  static String? _line(AppLocalizations l, String label, ProvedFigure f) {
    final value = _value(f, f.value, l.localeName);
    if (value == null) return null;
    return switch (f.op) {
      AnswerOp.sum => l.periodAiSum(label, value),
      AnswerOp.average => l.periodAiAverage(label, value),
      _ => null,
    };
  }
}

class _ChooseDialog extends StatefulWidget {
  const _ChooseDialog({required this.chosen});

  final List<String> chosen;

  @override
  State<_ChooseDialog> createState() => _ChooseDialogState();
}

class _ChooseDialogState extends State<_ChooseDialog> {
  late final Set<String> _picked = {...widget.chosen};

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = MaterialLocalizations.of(context);
    return AlertDialog(
      title: Text(l.weeklySupportChoose),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final g in kWeeklyGoals)
              CheckboxListTile(
                key: ValueKey('weekly-pick-$g'),
                value: _picked.contains(g),
                title: Text(decisionGoalLabel(l, g)),
                onChanged: (on) => setState(
                  () => on == true ? _picked.add(g) : _picked.remove(g),
                ),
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
          key: const ValueKey('weekly-pick-save'),
          onPressed: () => Navigator.of(context).pop(_picked.toList()),
          child: Text(m.okButtonLabel),
        ),
      ],
    );
  }
}
