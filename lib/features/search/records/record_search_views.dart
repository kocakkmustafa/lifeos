import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/app/di/found_record_delete.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/sourced_answer.dart';
import 'package:lifeos/domain/migration/legacy_value_converters.dart'
    show currencyMinorUnitExponent;
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/features/search/records/health_sum_card.dart';
import 'package:lifeos/features/search/records/ready_views.dart';
import 'package:lifeos/features/search/records/record_search_providers.dart';
import 'package:lifeos/features/search/records/search_hit_place.dart';
import 'package:lifeos/features/search/records/search_part_words.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_varlik_a.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Route of the view a hit opens.
String recordSearchPath(String id) =>
    '/search/record/${Uri.encodeComponent(id)}';

String _day(BuildContext context, int day) {
  final date = DateTime(day ~/ 10000, day ~/ 100 % 100, day % 100);
  return DateFormat.yMMMd(
    Localizations.localeOf(context).toString(),
  ).format(date);
}

IconData _kindIcon(String kind) => switch (kind) {
  kKindMeasurement => Icons.favorite_outline,
  kKindMovement => Icons.payments_outlined,
  kKindAsset => Icons.account_balance_wallet_outlined,
  kKindMemory => Icons.auto_stories_outlined,
  kKindIntent => Icons.flag_outlined,
  _ => Icons.event_note_outlined,
};

IconData _entityIcon(String entity) => switch (entity.split(':').first) {
  'person' => Icons.person_outline,
  'asset' => Icons.directions_car_outlined,
  'course' => Icons.school_outlined,
  'goal' => Icons.flag_outlined,
  _ => Icons.repeat,
};

/// The hits that hold the words asked for: what a count on a screen counts.
List<SearchHit> foundHits(List<SearchHit> hits) => [
  for (final hit in hits)
    if (!hit.loose) hit,
];

/// The records tab of the search screen: chips for the areas that are on and
/// the memory, then the hits, and under them apart the ones that are only
/// close to what was asked. Shows only hits; never a number of hidden ones.
class RecordSearchTab extends ConsumerWidget {
  const RecordSearchTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final chosen = ref.watch(recordFiltersProvider);
    final on = ref.watch(searchAreasOnProvider).asData?.value ?? 0;
    final hits = ref.watch(recordHitsProvider);
    final filters = ref.read(recordFiltersProvider.notifier);
    Widget chip(String label, bool selected, VoidCallback onTap) =>
        LifeChip(label: label, selected: selected, onTap: onTap);
    final areaChips = [
      (SearchSensitive.health, l10n.lifeModuleHealth),
      (SearchSensitive.finance, l10n.lifeModuleFinance),
      (SearchSensitive.relationships, l10n.settingsMemoryCategoryRelationships),
    ];
    Widget note(String text) => LifeCard(
      child: Text(
        text,
        style: LifeType.body(context).copyWith(color: p.inkSecondary),
      ),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (bit, label) in areaChips)
              // An area that is off has no chip: nothing of it can be found.
              if (on & bit != 0)
                chip(
                  label,
                  chosen.areas & bit != 0,
                  () => filters.toggleArea(bit),
                ),
            chip(
              l10n.settingsRowMemoryTitle,
              chosen.memoryOnly,
              filters.toggleMemory,
            ),
            if (chosen.entity != null)
              LifeChip(
                label: l10n.searchRecordRelated,
                icon: _entityIcon(chosen.entity!),
                selected: true,
                onTap: () => filters.setEntity(null),
              ),
          ],
        ),
        const SizedBox(height: 12),
        // Nothing asked yet: the ready views, not "nothing found".
        if (ref.watch(searchAsksNothingProvider))
          const ReadyViewChips()
        else
          ...hits.when(
            loading: () => [
              Center(child: CircularProgressIndicator(color: p.accent)),
            ],
            // A failed search shows no detail: it could carry record words.
            error: (_, _) => [note(l10n.searchNoResultsMessage)],
            data: (items) {
              if (items.isEmpty) {
                return [note(l10n.searchNoResultsMessage), const _AreasOff()];
              }
              final found = foundHits(items);
              final related = [
                for (final hit in items)
                  if (hit.loose) hit,
              ];
              Widget line(String text) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  text,
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: p.inkSecondary),
                ),
              );
              Widget rows(List<SearchHit> hits) => LifeCard(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    for (var i = 0; i < hits.length; i++)
                      _hitRow(context, hits[i], i < hits.length - 1),
                  ],
                ),
              );
              return [
                if (found.isNotEmpty) ...[
                  line(
                    found.length < kSearchDefaultLimit
                        ? s.searchResultCount(found.length)
                        : l10n.searchShowingLatest(found.length),
                  ),
                  const _AnswerTotal(),
                  const HealthSumCard(),
                  rows(found),
                ],
                // Close to what was asked, not it: apart and never counted.
                if (related.isNotEmpty) ...[
                  if (found.isNotEmpty) const SizedBox(height: 16),
                  KeyedSubtree(
                    key: const ValueKey('record-hits-related'),
                    child: Semantics(
                      header: true,
                      child: line(l10n.searchRecordRelated),
                    ),
                  ),
                  rows(related),
                ],
              ];
            },
          ),
      ],
    );
  }

  Widget _hitRow(BuildContext context, SearchHit hit, bool divider) => LifeRow(
    key: ValueKey('record-hit-${hit.ref}'),
    title: _day(context, hit.day),
    subtitle: hitText(context, hit),
    trailing: Icon(_kindIcon(hit.kind), size: 18),
    divider: divider,
    onTap: () => context.push(recordSearchPath(hit.ref)),
  );
}

/// LIFEOS-M07: under "nothing found" while a memory category is off: says so
/// and leads to the switches, and turns none on. It reads only the switches,
/// never a record, so it tells nothing of what a closed category holds.
class _AreasOff extends ConsumerWidget {
  const _AreasOff();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(searchAreasOnProvider).asData?.value;
    if (on == null || on == SearchSensitive.all) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: LifeCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.searchAreasOffNote,
              key: const ValueKey('record-areas-off'),
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).inkSecondary),
            ),
            const SizedBox(height: 12),
            LifeChip(
              key: const ValueKey('record-areas-off-open'),
              label: l10n.searchAreasOffOpen,
              icon: Icons.tune,
              selected: false,
              onTap: () => context.push('/settings/ai-memory'),
            ),
          ],
        ),
      ),
    );
  }
}

/// The record a hit opens, read again from the records now. Gone, of another
/// owner or of an area that is off: one plain line, nothing of the record.
class RecordSearchView extends ConsumerWidget {
  const RecordSearchView({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final record = ref.watch(openedRecordProvider(id));
    Widget gone() => LifeCard(
      child: Text(
        l10n.searchRecordGone,
        style: LifeType.body(context).copyWith(color: p.inkSecondary),
      ),
    );
    return LifeScreenScaffold(
      title: l10n.searchTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: record.when(
          loading: () => [
            Center(child: CircularProgressIndicator(color: p.accent)),
          ],
          error: (_, _) => [gone()],
          data: (hit) => hit == null
              ? [gone()]
              : [
                  LifeCard(
                    title: _day(context, hit.day),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(_kindIcon(hit.kind), size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SelectableText(
                            hitText(context, hit),
                            style: LifeType.body(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Where it is listed and can be changed, one tap away.
                  if (searchHitPlace(hit.ref) case final String place)
                    _OpenPlace(id: id, place: place),
                  _DeleteRecord(id: id, hit: hit),
                  for (final entity in hit.entities)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: LifeChip(
                        key: ValueKey('record-entity-$entity'),
                        label: l10n.searchRecordRelated,
                        icon: _entityIcon(entity),
                        selected: false,
                        onTap: () {
                          ref
                              .read(recordFiltersProvider.notifier)
                              .setEntity(entity);
                          context.pop();
                        },
                      ),
                    ),
                ],
        ),
      ),
    );
  }
}

/// Opens the screen that lists the record.
class _OpenPlace extends ConsumerStatefulWidget {
  const _OpenPlace({required this.id, required this.place});

  final String id;
  final String place;

  @override
  ConsumerState<_OpenPlace> createState() => _OpenPlaceState();
}

class _OpenPlaceState extends ConsumerState<_OpenPlace> {
  bool _busy = false;

  /// Reads the record once more: deleted in the meantime, the view says so
  /// and no screen without it is opened. Back from there it is read again:
  /// it may have been changed or deleted.
  Future<void> _go() async {
    if (_busy) return;
    _busy = true;
    final container = ProviderScope.containerOf(context, listen: false);
    void again() => container
      ..invalidate(openedRecordProvider(widget.id))
      ..invalidate(recordHitsProvider);
    try {
      final there = await ref.refresh(openedRecordProvider(widget.id).future);
      if (there == null || !mounted) return;
      await context.push(widget.place);
      again();
    } catch (_) {
      // Not readable now: the view shows it, nothing is opened.
      again();
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: LifeChip(
      key: const ValueKey('record-open-place'),
      label: AppLocalizations.of(context)!.searchRecordOpenPlace,
      icon: Icons.open_in_new,
      selected: false,
      onTap: _go,
    ),
  );
}

/// Deletes the opened record after a question; nothing where the app cannot
/// take this one record alone.
class _DeleteRecord extends ConsumerStatefulWidget {
  const _DeleteRecord({required this.id, required this.hit});

  final String id;
  final SearchHit hit;

  @override
  ConsumerState<_DeleteRecord> createState() => _DeleteRecordState();
}

class _DeleteRecordState extends ConsumerState<_DeleteRecord> {
  bool _busy = false;

  Future<void> _delete() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    // Taken before the question: a refresh while it is open builds the view
    // anew, and the answer still counts for the record it was asked about.
    final route = ModalRoute.of(context);
    final deletes = ref.read(foundRecordDeleteProvider);
    final hit = widget.hit;
    // The owner the record is shown under, not the one after the question.
    final owner = ref.read(searchOwnerProvider).owner;
    setState(() => _busy = true);
    try {
      final more = await deletes.takesOthers(hit);
      if (!mounted) return;
      final yes = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: Text(l10n.financeDeleteConfirmTitle),
          content: Text(
            hit.ref.startsWith('table:courses:')
                ? '${l10n.coursesDeleteAlso} ${l10n.coursesDeleteConfirmBody}'
                : more
                ? l10n.assetsDeleteConfirmBody
                : l10n.financeDeleteConfirmBody,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(d).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              key: const ValueKey('record-delete-yes'),
              onPressed: () => Navigator.of(d).pop(true),
              child: Text(l10n.delete),
            ),
          ],
        ),
      );
      if (yes != true) return;
      final result = await deletes.delete(hit, owner: owner);
      // A refused undo is offered again with its answer. The view may be gone
      // by then: nothing here reads it.
      void say(String words, {required bool offer}) => messenger.showSnackBar(
        SnackBar(
          // One with an action would stay until it is touched.
          persist: false,
          duration: const Duration(seconds: 6),
          action: !offer || !deletes.undoable(hit)
              ? null
              : SnackBarAction(
                  label: l10n.stripUndo,
                  onPressed: () async {
                    final back = await deletes.undo(hit, owner: owner);
                    say(
                      back ? l10n.stripUndone : l10n.storyHistoryNotDone,
                      offer: !back,
                    );
                  },
                ),
          content: Text(words),
        ),
      );
      say(switch (result) {
        FoundDeleteResult.deleted => l10n.chatDeletedOk,
        FoundDeleteResult.gone => l10n.searchRecordGone,
        FoundDeleteResult.unfinished => l10n.chatEraseUnfinished,
        FoundDeleteResult.notDone => l10n.storyHistoryNotDone,
      }, offer: result == FoundDeleteResult.deleted);
      // Back to the hits, which are asked again.
      if (result == FoundDeleteResult.deleted &&
          (route?.isCurrent ?? false) &&
          router.canPop()) {
        router.pop();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(foundRecordDeletableProvider(widget.id)).asData?.value !=
        true) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: LifeChip(
        key: const ValueKey('record-delete'),
        label: AppLocalizations.of(context)!.delete,
        icon: Icons.delete_outline,
        selected: false,
        onTap: _delete,
      ),
    );
  }
}

/// [minor] units of [currency] as money of [locale], with the digits the
/// app's own currency table gives; null for a currency it does not know.
@visibleForTesting
String? answerMoney(num minor, String currency, String locale) {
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
  ).format(minor / scale);
}

/// L2-095: the sum of the found records, shown only when it is proved, and
/// under it each record it is computed from with its own amount, one by one
/// (see [recordAnswerProvider]). Nothing while it is computed or when there
/// is no proof.
class _AnswerTotal extends ConsumerWidget {
  const _AnswerTotal();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answer = ref.watch(recordAnswerProvider).asData?.value;
    final sum = answer?.figures
        .where((f) => f.op == AnswerOp.sum && f.field == kMoneyField)
        .firstOrNull;
    final currency = sum?.currency;
    if (answer == null || sum == null || currency == null) {
      return const SizedBox.shrink();
    }
    final locale = Localizations.localeOf(context).toLanguageTag();
    final total = answerMoney(sum.value, currency, locale);
    if (total == null) return const SizedBox.shrink();
    final words = {
      for (final hit in answer.sources) hit.ref: hitText(context, hit),
    };
    final p = LifePalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LifeCard(
        key: const ValueKey('record-answer-total'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.searchAnswerTotal(total),
              style: LifeType.body(context),
            ),
            for (var i = 0; i < sum.refs.length; i++)
              Padding(
                key: ValueKey('record-answer-source-${sum.refs[i]}'),
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${answerMoney(sum.values[i], currency, locale)} · '
                  '${words[sum.refs[i]] ?? ''}',
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: p.inkSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
