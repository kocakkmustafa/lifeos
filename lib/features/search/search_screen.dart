import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/search/search_index.dart' show SearchHit;
import 'package:lifeos/core/search/search_switch.dart';
import 'package:lifeos/features/search/presentation/assistant_question.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/search/records/record_search_providers.dart';
import 'package:lifeos/features/search/records/record_search_views.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_varlik_a.dart';
import 'package:lifeos/shared/design/tokens.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.recordSearch = kRecordSearch});

  /// L2-093: the records tab; off while [kRecordSearch] is off.
  final bool recordSearch;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // L2-164: a question the assistant handed over for this owner stands in
    // the field and is searched; any other open is as before.
    Future.microtask(() {
      if (!mounted) return;
      // L2-094: the field is empty on every open, so no word and no days
      // of the last visit are searched behind it.
      if (widget.recordSearch) _askNothing();
      final question = ref.read(assistantQuestionProvider.notifier).take();
      if (question == null) return;
      setState(() => _controller.text = question);
      ref.read(searchQueryProvider.notifier).setQuery(question);
    });
    Future.microtask(() {
      HiveService.appendLog({
        'level': 'info',
        'tag': 'search',
        'message': 'search_opened',
        'timestamp': DateTime.now().toIso8601String(),
      });
    });
  }

  void _askNothing() {
    _debounce?.cancel();
    _controller.clear();
    ref.read(searchQueryProvider.notifier).setQuery('');
    ref.invalidate(searchFiltersProvider);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = ref.watch(searchQueryProvider);
    final filters = ref.watch(searchFiltersProvider);
    final data = ref.watch(searchDataProvider);
    final entryResults = ref.watch(filteredEntriesProvider);
    final categoryResults = ref.watch(filteredCategoriesProvider);

    final p = LifePalette.of(context);
    final records = widget.recordSearch;
    if (records) {
      // What one account asked is not asked again for the next one.
      ref.listen(searchOwnerProvider, (before, now) {
        if (before != now) _askNothing();
      });
      // The record filters are empty again when the areas change; the days
      // of a ready view go with them.
      ref.listen(searchAreasOnProvider, (before, now) {
        final old = before?.value, on = now.asData?.value; // loading keeps old
        if (old != null && on != null && old != on) {
          ref.invalidate(searchFiltersProvider);
        }
      });
    }
    final recordHits = records
        ? ref.watch(recordHitsProvider).asData?.value ?? const <SearchHit>[]
        : const <SearchHit>[];
    // Counted are the hits of the words; with only close ones there is
    // something to see and nothing to count.
    final recordCount = foundHits(recordHits).length;
    return DefaultTabController(
      length: records ? 3 : 2,
      child: LifeScreenScaffold(
        title: l10n.searchTitle,
        showBack: true,
        child: data.when(
          loading: () =>
              Center(child: CircularProgressIndicator(color: p.accent)),
          error: (error, _) => _errorView(context, error),
          data: (_) => NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _searchBar(),
                      const SizedBox(height: 12),
                      _filterRow(filters),
                      const SizedBox(height: 12),
                      _categoryFilter(),
                      const SizedBox(height: 8),
                      TabBar(
                        labelColor: p.accentText,
                        unselectedLabelColor: p.inkSecondary,
                        indicatorColor: p.accent,
                        dividerColor: p.line,
                        tabs: [
                          if (records)
                            Tab(
                              text: recordCount == 0 && recordHits.isNotEmpty
                                  ? l10n.searchRecordRelated
                                  : l10n.searchTabRecords(recordCount),
                            ),
                          Tab(text: l10n.searchTabEntries(entryResults.total)),
                          Tab(
                            text: l10n.searchTabCategories(
                              categoryResults.total,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
            body: TabBarView(
              children: [
                if (records) const RecordSearchTab(),
                _entriesList(query, entryResults),
                _categoriesList(query, categoryResults),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyCard(String text) => LifeCard(
    child: Text(
      text,
      style: LifeType.body(
        context,
      ).copyWith(color: LifePalette.of(context).inkSecondary),
    ),
  );

  List<Widget> _resultBody(
    String query,
    SearchResults results,
    String hint,
    List<Widget> rows,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    if (query.trim().isEmpty) return [_emptyCard(hint)];
    if (results.total == 0) {
      return [_emptyCard(l10n.searchNoResultsMessage)];
    }
    return [
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          results.total > results.items.length
              ? l10n.searchShowingLatest(results.items.length)
              : s.searchResultCount(results.total),
          style: LifeType.caption(
            context,
          ).copyWith(color: LifePalette.of(context).inkSecondary),
        ),
      ),
      LifeCard(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(children: rows),
      ),
    ];
  }

  Widget _entriesList(String query, SearchResults<SearchEntryHit> results) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: _resultBody(query, results, l10n.searchEntriesHint, [
        for (var i = 0; i < results.items.length; i++)
          _entryTile(context, results.items[i], i < results.items.length - 1),
      ]),
    );
  }

  Widget _categoriesList(String query, SearchResults results) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: _resultBody(query, results, l10n.searchCategoriesHint, [
        for (var i = 0; i < results.items.length; i++)
          _categoryTile(
            context,
            results.items[i] as Tracker,
            i < results.items.length - 1,
          ),
      ]),
    );
  }

  Widget _searchBar() {
    final l10n = AppLocalizations.of(context)!;
    return TextField(
      controller: _controller,
      autofocus: true,
      focusNode: _focusNode,
      decoration: InputDecoration(
        labelText: l10n.searchFieldLabel,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: l10n.searchClearTooltip,
                icon: const Icon(Icons.close),
                onPressed: () {
                  _debounce?.cancel();
                  _controller.clear();
                  ref.read(searchQueryProvider.notifier).setQuery('');
                  setState(() {});
                },
              ),
      ),
      onChanged: (value) {
        _debounce?.cancel();
        _debounce = Timer(const Duration(milliseconds: 300), () {
          ref.read(searchQueryProvider.notifier).setQuery(value.trim());
        });
        setState(() {});
      },
    );
  }

  Widget _filterRow(SearchFilters filters) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _chip(
          l10n.searchFilterAll,
          filters.preset == SearchDatePreset.all,
          () => ref
              .read(searchFiltersProvider.notifier)
              .setPreset(SearchDatePreset.all),
        ),
        _chip(
          '7d',
          filters.preset == SearchDatePreset.last7,
          () => ref
              .read(searchFiltersProvider.notifier)
              .setPreset(SearchDatePreset.last7),
        ),
        _chip(
          '30d',
          filters.preset == SearchDatePreset.last30,
          () => ref
              .read(searchFiltersProvider.notifier)
              .setPreset(SearchDatePreset.last30),
        ),
        _chip(
          l10n.searchFilterCustom,
          filters.preset == SearchDatePreset.custom,
          () async {
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
              lastDate: DateTime.now(),
              initialDateRange: DateTimeRange(
                start:
                    filters.customStart ??
                    DateTime.now().subtract(const Duration(days: 6)),
                end: filters.customEnd ?? DateTime.now(),
              ),
            );
            if (picked == null) return;
            ref
                .read(searchFiltersProvider.notifier)
                .setCustomRange(picked.start, picked.end);
          },
        ),
        LifeChip(
          label: l10n.searchIncludeArchived,
          selected: filters.includeArchived,
          onTap: () => ref
              .read(searchFiltersProvider.notifier)
              .setIncludeArchived(!filters.includeArchived),
        ),
      ],
    );
  }

  Widget _categoryFilter() {
    final l10n = AppLocalizations.of(context)!;
    final data = ref.watch(searchDataProvider).asData?.value;
    final filters = ref.watch(searchFiltersProvider);
    final categories = data?.categories ?? [];
    return DropdownButtonFormField<String?>(
      isExpanded: true,
      initialValue: filters.categoryId,
      decoration: InputDecoration(labelText: l10n.searchFieldCategory),
      items: [
        DropdownMenuItem(value: null, child: Text(l10n.searchAllCategories)),
        ...categories.map(
          (c) => DropdownMenuItem(value: c.id, child: Text(c.title)),
        ),
      ],
      onChanged: (value) =>
          ref.read(searchFiltersProvider.notifier).setCategoryId(value),
    );
  }

  Widget _entryTile(BuildContext context, SearchEntryHit hit, bool divider) {
    final dateKey = hit.entry.dateKey;
    final valueText = _formatValue(hit.entry);
    final note = hit.entry.note?.trim() ?? '';
    return LifeRow(
      title: '${hit.categoryTitle} · $dateKey',
      subtitle: note.isEmpty ? valueText : '$valueText · $note',
      divider: divider,
      onTap: () => context.push('/log/edit?date=$dateKey'),
    );
  }

  Widget _categoryTile(BuildContext context, Tracker tracker, bool divider) {
    final l10n = AppLocalizations.of(context)!;
    return LifeRow(
      title: tracker.title,
      subtitle: tracker.isArchived
          ? l10n.searchCategoryArchived
          : l10n.searchCategoryActive,
      divider: divider,
      onTap: () => context.push('/trackers/${tracker.id}'),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) =>
      LifeChip(label: label, selected: selected, onTap: onTap);

  Widget _errorView(BuildContext context, Object error) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        LifeCard(
          title: l10n.searchErrorTitle,
          child: FailureDetailBlock(
            failure: appFailureFrom(error),
            style: LifeType.body(context),
          ),
        ),
      ],
    );
  }

  String _formatValue(TrackerEntry entry) {
    if (entry.valueText != null && entry.valueText!.trim().isNotEmpty) {
      return entry.valueText!;
    }
    if (entry.valueBool != null) {
      return entry.valueBool! ? 'true' : 'false';
    }
    if (entry.valueNum != null) {
      return entry.valueNum!.toString();
    }
    return entry.value.toString();
  }
}
