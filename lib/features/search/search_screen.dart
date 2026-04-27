import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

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
    Future.microtask(() {
      HiveService.appendLog({
        'level': 'info',
        'tag': 'search',
        'message': 'search_opened',
        'timestamp': DateTime.now().toIso8601String(),
      });
    });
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
    final query = ref.watch(searchQueryProvider);
    final filters = ref.watch(searchFiltersProvider);
    final data = ref.watch(searchDataProvider);
    final entryResults = ref.watch(filteredEntriesProvider);
    final categoryResults = ref.watch(filteredCategoriesProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Search'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Entries (${entryResults.total})'),
              Tab(text: 'Categories (${categoryResults.total})'),
            ],
          ),
        ),
        body: data.when(
          loading: () => StateView.loading(
            title: 'Loading',
            message: 'Preparing search…',
          ),
          error: (error, _) => _errorView(context, error),
          data: (_) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _searchBar(),
                    const SizedBox(height: 8),
                    _filterRow(filters),
                    const SizedBox(height: 8),
                    _categoryFilter(),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _entriesList(query, entryResults),
                    _categoriesList(query, categoryResults),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _entriesList(
    String query,
    SearchResults<SearchEntryHit> results,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (query.trim().isEmpty)
          StateView.empty(
            title: 'Type to search',
            message: 'Search entries by note, value, or category.',
          )
        else if (results.total == 0)
          StateView.empty(title: 'No results', message: 'Try another search.')
        else ...[
          if (results.total > results.items.length)
            Text(
              'Showing latest ${results.items.length} (refine to see more)',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: results.items.length,
            itemBuilder: (context, index) {
              final hit = results.items[index];
              return _entryTile(context, hit);
            },
          ),
        ],
      ],
    );
  }

  Widget _categoriesList(
    String query,
    SearchResults results,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (query.trim().isEmpty)
          StateView.empty(
            title: 'Type to search',
            message: 'Search categories by title.',
          )
        else if (results.total == 0)
          StateView.empty(title: 'No results', message: 'Try another search.')
        else ...[
          if (results.total > results.items.length)
            Text(
              'Showing latest ${results.items.length} (refine to see more)',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: results.items.length,
            itemBuilder: (context, index) {
              final tracker = results.items[index] as Tracker;
              return _categoryTile(context, tracker);
            },
          ),
        ],
      ],
    );
  }

  Widget _searchBar() {
    return TextField(
      controller: _controller,
      autofocus: true,
      focusNode: _focusNode,
      decoration: InputDecoration(
        labelText: 'Search',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Temizle',
                onPressed: () {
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
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _chip(
            'All',
            filters.preset == SearchDatePreset.all,
            () => ref
                .read(searchFiltersProvider.notifier)
                .setPreset(SearchDatePreset.all)),
        _chip(
            '7d',
            filters.preset == SearchDatePreset.last7,
            () => ref
                .read(searchFiltersProvider.notifier)
                .setPreset(SearchDatePreset.last7)),
        _chip(
            '30d',
            filters.preset == SearchDatePreset.last30,
            () => ref
                .read(searchFiltersProvider.notifier)
                .setPreset(SearchDatePreset.last30)),
        _chip('Custom', filters.preset == SearchDatePreset.custom, () async {
          final picked = await showDateRangePicker(
            context: context,
            firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
            lastDate: DateTime.now(),
            initialDateRange: DateTimeRange(
              start: filters.customStart ??
                  DateTime.now().subtract(const Duration(days: 6)),
              end: filters.customEnd ?? DateTime.now(),
            ),
          );
          if (picked == null) return;
          ref.read(searchFiltersProvider.notifier).setCustomRange(
                picked.start,
                picked.end,
              );
        }),
        FilterChip(
          label: const Text('Include archived'),
          selected: filters.includeArchived,
          onSelected: (v) =>
              ref.read(searchFiltersProvider.notifier).setIncludeArchived(v),
        ),
      ],
    );
  }

  Widget _categoryFilter() {
    final data = ref.watch(searchDataProvider).asData?.value;
    final filters = ref.watch(searchFiltersProvider);
    final categories = data?.categories ?? [];
    return DropdownButtonFormField<String?>(
      initialValue: filters.categoryId,
      decoration: const InputDecoration(labelText: 'Category'),
      items: [
        const DropdownMenuItem(value: null, child: Text('All categories')),
        ...categories.map((c) => DropdownMenuItem(
              value: c.id,
              child: Text(c.title),
            )),
      ],
      onChanged: (value) =>
          ref.read(searchFiltersProvider.notifier).setCategoryId(value),
    );
  }

  Widget _entryTile(BuildContext context, SearchEntryHit hit) {
    final dateKey = hit.entry.dateKey;
    final valueText = _formatValue(hit.entry);
    return Card(
      child: ListTile(
        title: Text('${hit.categoryTitle} • $dateKey'),
        subtitle: Text(
          '$valueText${hit.entry.note?.trim().isEmpty ?? true ? '' : ' • ${hit.entry.note}'}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/log/edit?date=$dateKey'),
      ),
    );
  }

  Widget _categoryTile(BuildContext context, Tracker tracker) {
    return Card(
      child: ListTile(
        title: Text(tracker.title),
        subtitle: Text(tracker.isArchived ? 'Archived' : 'Active'),
        trailing:
            tracker.pinnedRank != null ? const Icon(Icons.push_pin) : null,
        onTap: () => context.push('/trackers/${tracker.id}'),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }

  Widget _errorView(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 32),
            const SizedBox(height: 8),
            const Text(
              'Failed to load search',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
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
