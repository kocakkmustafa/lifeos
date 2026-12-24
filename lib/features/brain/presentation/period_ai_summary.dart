/// L2-101 — the AI part of the week and month summary, under the computed
/// period card. The person asks for it; the menu of figures (no value, no
/// record, no word of theirs) is shown in the consent dialog before it is
/// sent; the model only picks; every picked number is computed again from
/// its records and shown with the app's words, labelled as chosen by AI,
/// with its sources one by one. What cannot be proved is not said.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/app/di/period_narrator_binding.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/search/period_answer.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/sourced_answer.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/domain/migration/legacy_value_converters.dart'
    show currencyMinorUnitExponent;
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/period_digest.dart';
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/features/brain/presentation/period_summary_card.dart'
    show periodSummaryNowProvider;
import 'package:lifeos/features/search/records/record_search_providers.dart'
    show searchAreasOnProvider, searchOwnerProvider;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart' hide LifeDomain;
import 'package:lifeos/shared/widgets/ai_text_sharing.dart';

/// The search area of [area], or null: only an area a record carries by its
/// structure can be summed up; the others (and an unknown one) never.
String? periodAiAreaKey(LifeDomain? area) => switch (area) {
  LifeDomain.health => 'health',
  LifeDomain.finance => 'finance',
  _ => null,
};

/// First and last day key of the period of [now] so far.
(int, int) periodAiDays(SummaryPeriodKind period, DateTime now) {
  final window = switch (period) {
    SummaryPeriodKind.week => SummaryWindow.weekOf(now),
    SummaryPeriodKind.month => SummaryWindow.monthOf(now),
  };
  final local = now.toLocal();
  return (periodDayKey(window.startDay), periodDayKey(local));
}

/// The name of what a figure counts, in the app's words.
String periodAiLabel(AppLocalizations l, PeriodMenuEntry e) {
  if (e.figure.field == kMoneyField || e.names.containsKey('direction')) {
    switch (e.names['direction']) {
      case 'out':
        return l.financeEntryNounExpense;
      case 'in':
        return l.financeEntryNounIncome;
    }
  }
  final metric = e.names['metric'];
  if (metric != null) return canonicalInsightLabel(l, metric) ?? metric;
  return canonicalInsightLabel(l, e.kind) ?? e.kind;
}

/// The app's words of a line, with `{0}` where its number goes.
String periodAiTemplate(AppLocalizations l, PeriodMenuEntry e) {
  final label = periodAiLabel(l, e);
  const slot = '{0}';
  return switch (e.figure.op) {
    AnswerOp.count => l.periodAiCount(label, slot),
    AnswerOp.sum => l.periodAiSum(label, slot),
    AnswerOp.average => l.periodAiAverage(label, slot),
    AnswerOp.min => l.periodAiMin(label, slot),
    AnswerOp.max => l.periodAiMax(label, slot),
  };
}

/// [figure] as the person reads it, or null when it cannot be shown right
/// (money of a currency the app does not know).
String? periodAiValue(ProvedFigure figure, String locale) {
  final currency = figure.currency;
  if (figure.field == kMoneyField) {
    if (currency == null) return null;
    final digits = currencyMinorUnitExponent(currency);
    if (digits == null) return null;
    var scale = 1;
    for (var i = 0; i < digits; i++) {
      scale *= 10;
    }
    return NumberFormat.currency(
      locale: locale,
      name: currency,
      symbol: NumberFormat.simpleCurrency(
        locale: locale,
        name: currency,
      ).currencySymbol,
      decimalDigits: digits,
    ).format(figure.value / scale);
  }
  final f = NumberFormat.decimalPattern(locale)..maximumFractionDigits = 2;
  return f.format(figure.value);
}

sealed class _State {
  const _State();
}

final class _Idle extends _State {
  const _Idle();
}

final class _Busy extends _State {
  const _Busy();
}

final class _Nothing extends _State {
  const _Nothing();
}

final class _Failed extends _State {
  const _Failed(this.error);
  final AiGatewayException error;
}

final class _Shown extends _State {
  const _Shown(this.lines);
  final List<(String, PeriodLine)> lines;
}

/// The AI part of the summary of [area] and [period].
class PeriodAiSummary extends ConsumerStatefulWidget {
  const PeriodAiSummary({super.key, required this.area, required this.period});

  final LifeDomain area;
  final SummaryPeriodKind period;

  @override
  ConsumerState<PeriodAiSummary> createState() => _PeriodAiSummaryState();
}

class _PeriodAiSummaryState extends ConsumerState<PeriodAiSummary> {
  _State _state = const _Idle();

  /// A new value drops whatever an older run brings back.
  int _run = 0;

  void _reset() {
    _run++;
    if (mounted) setState(() => _state = const _Idle());
  }

  Future<void> _ask() async {
    final areaKey = periodAiAreaKey(widget.area);
    if (areaKey == null) return;
    final run = ++_run;
    bool stale() => !mounted || run != _run;
    setState(() => _state = const _Busy());
    try {
      await _runAsk(areaKey, stale);
    } on AiGatewayException catch (e) {
      if (stale()) return;
      setState(() => _state = _Failed(e));
    } catch (_) {
      // A failing store or index: nothing is said (the error carries no
      // data and is not shown).
      if (stale()) return;
      setState(() => _state = const _Nothing());
    }
  }

  Future<void> _runAsk(String areaKey, bool Function() stale) async {
    final l = AppLocalizations.of(context)!;
    final index = ref.read(searchIndexProvider);
    final owner = ref.read(searchOwnerProvider).owner;
    final mask = await ref.read(searchAreasOnProvider.future);
    if (stale()) return;
    final now = ref.read(periodSummaryNowProvider)();
    final (from, to) = periodAiDays(widget.period, now);
    final menu = await buildPeriodMenu(
      index,
      areaKey: areaKey,
      fromDay: from,
      toDay: to,
      owner: owner,
      enabledMask: mask,
      now: now,
    );
    if (stale()) return;
    if (menu == null) {
      setState(() => _state = const _Nothing());
      return;
    }
    final prompt = periodMenuPrompt(
      menu,
      period: widget.period == SummaryPeriodKind.week ? 'week' : 'month',
    );
    if (!mounted) return;
    final grant = await requestAiTextSharing(
      context,
      ref,
      AiTextTask.ask,
      prompt,
    );
    if (stale()) return;
    if (grant == null) {
      setState(() => _state = const _Idle());
      return;
    }
    final reply = await ref.read(periodNarratorProvider).pick(grant, prompt);
    if (stale()) return;
    final picks = readPeriodPicks(reply, menu);
    final ownerNow = ref.read(searchOwnerProvider).owner;
    final maskNow = await ref.read(searchAreasOnProvider.future);
    if (stale()) return;
    final lines = picks == null
        ? null
        : await provePeriodPicks(
            index,
            menu,
            picks,
            owner: ownerNow,
            enabledMask: maskNow,
            now: now,
            template: (e) => periodAiTemplate(l, e),
          );
    if (stale()) return;
    final shown = <(String, PeriodLine)>[];
    for (final line in lines ?? const <PeriodLine>[]) {
      final value = periodAiValue(line.figure, l.localeName);
      final template = line.answer.template;
      if (value == null || template == null) {
        shown.clear();
        break;
      }
      shown.add((template.replaceAll('{0}', value), line));
    }
    setState(() => _state = shown.isEmpty ? const _Nothing() : _Shown(shown));
  }

  @override
  Widget build(BuildContext context) {
    // Another owner, an erasure, a restore or a change of the areas: what
    // was shown or is on its way belongs to the old state.
    ref.listen(searchOwnerProvider, (_, _) => _reset());
    ref.listen(searchAreasOnProvider, (_, _) => _reset());
    // A record saved, changed or removed anywhere in the app.
    ref.listen(appRefreshProvider, (_, _) => _reset());
    final l = AppLocalizations.of(context)!;
    if (periodAiAreaKey(widget.area) == null) return const SizedBox.shrink();
    final state = _state;
    return Padding(
      padding: const EdgeInsets.only(top: LifeTokens.space2),
      child: Column(
        key: const ValueKey('period-ai-summary'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          switch (state) {
            _Idle() => TextButton.icon(
              key: const ValueKey('period-ai-ask'),
              onPressed: _ask,
              icon: const Icon(Icons.auto_awesome_outlined, size: 18),
              label: Text(l.periodAiAsk),
            ),
            _Busy() => const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            _Nothing() => _Again(
              text: l.periodAiNothing,
              textKey: const ValueKey('period-ai-nothing'),
              ask: _ask,
              l: l,
            ),
            _Failed(:final error) => _Again(
              text: aiGatewayFailureText(l, error),
              textKey: const ValueKey('period-ai-failed'),
              ask: _ask,
              l: l,
            ),
            _Shown(:final lines) => _Lines(lines: lines, l: l),
          },
        ],
      ),
    );
  }
}

/// A note and the button to ask again.
class _Again extends StatelessWidget {
  const _Again({
    required this.text,
    required this.textKey,
    required this.ask,
    required this.l,
  });

  final String text;
  final Key textKey;
  final VoidCallback ask;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(text, key: textKey, style: LifeType.caption(context)),
      TextButton.icon(
        key: const ValueKey('period-ai-ask'),
        onPressed: ask,
        icon: const Icon(Icons.auto_awesome_outlined, size: 18),
        label: Text(l.periodAiAsk),
      ),
    ],
  );
}

class _Lines extends StatelessWidget {
  const _Lines({required this.lines, required this.l});

  final List<(String, PeriodLine)> lines;
  final AppLocalizations l;

  String _source(SearchSource s, String locale, String label) {
    final d = s.hit.day;
    final day = DateTime(d ~/ 10000, d ~/ 100 % 100, d % 100);
    final date = DateFormat.MMMd(locale).format(day);
    final value = s.value;
    // The app's words only: the date and the record's own number, or the
    // name of what was counted; never the words of the record.
    return '$date · ${value ?? label}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('period-ai-lines'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.periodAiLabel,
          key: const ValueKey('period-ai-label'),
          style: LifeType.caption(context),
        ),
        for (final (i, (text, line)) in lines.indexed)
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              key: ValueKey('period-ai-line-$i'),
              tilePadding: EdgeInsets.zero,
              title: Text(text, style: LifeType.body(context)),
              subtitle: Text(
                l.periodAiSources(line.answer.sources.length),
                style: LifeType.caption(context),
              ),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final s in sourcesOf(line, l.localeName))
                  Text(
                    _source(s, l.localeName, periodAiLabel(l, line.entry)),
                    style: LifeType.caption(context),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One source of a line with the number it gave, as shown.
class SearchSource {
  const SearchSource(this.hit, this.value);
  final SearchHit hit;
  final String? value;
}

/// The sources of [line] one by one, each with its own number when the
/// figure reads one.
List<SearchSource> sourcesOf(PeriodLine line, String locale) {
  final f = line.figure;
  return [
    for (final (i, hit) in line.answer.sources.indexed)
      SearchSource(
        hit,
        f.values.length == line.answer.sources.length
            ? periodAiValue(
                ProvedFigure(
                  op: f.op,
                  value: f.values[i],
                  refs: [hit.ref],
                  field: f.field,
                  currency: f.currency,
                  unit: f.unit,
                ),
                locale,
              )
            : null,
      ),
  ];
}
