import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/monthly/presentation/monthly_provider.dart';
import '../../core/domain/category_models.dart';
import '../common/back_fab.dart';
import '../common/bottom_nav_bar.dart';

class MonthlyScreen extends ConsumerWidget {
  const MonthlyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(monthlyProvider);

    final firstDay = DateTime(state.year, state.month, 1);
    final startOffset = (firstDay.weekday + 6) % 7; // Monday=0
    final totalCells = startOffset + state.days.length;
    final rows = (totalCells / 7).ceil();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Monthly • ${state.year}-${state.month.toString().padLeft(2, '0')}',
        ),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
        actions: [
          IconButton(
            tooltip: 'Prev',
            onPressed: () => ref.read(monthCursorProvider.notifier).prev(),
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            tooltip: 'Next',
            onPressed: () => ref.read(monthCursorProvider.notifier).next(),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _totalsCard(state),
            const SizedBox(height: 12),
            _weekHeader(),
            const SizedBox(height: 8),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  childAspectRatio: 1.15,
                ),
                itemCount: rows * 7,
                itemBuilder: (context, index) {
                  final dayIndex = index - startOffset;
                  if (dayIndex < 0 || dayIndex >= state.days.length) {
                    return const SizedBox.shrink();
                  }
                  final day = state.days[dayIndex];
                  return _dayCell(context, day, state);
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(),
      floatingActionButton: const AppBackFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }

  Widget _totalsCard(MonthState state) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            ...state.categories.map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: _parseColor(c.category.colorHex),
                      child: Icon(
                        IconData(c.category.iconCodePoint,
                            fontFamily: c.category.iconFontFamily),
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('${c.category.title}: ${c.count}',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    Text('Best streak: ${c.bestStreak}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _weekHeader() {
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Row(
      children: labels
          .map((l) => Expanded(
                child: Center(
                  child: Text(
                    l,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Color _heatColor(BuildContext context, MonthDay day) {
    if (!day.hasData) return Colors.transparent;

    final base = Theme.of(context).colorScheme.primary;
    final opacity = switch (day.score) {
      0 => 0.10,
      1 => 0.22,
      2 => 0.36,
      _ => 0.52,
    };
    return base.withOpacity(opacity);
  }

  Widget _dayCell(BuildContext context, MonthDay day, MonthState state) {
    final dayNum = day.date.day;
    final completedCount = day.completedByCategoryId.values.where((v) => v).length;
    final total = day.completedByCategoryId.length;
    final completedColors = day.completedByCategoryId.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    return InkWell(
      onTap: () => _openEdit(context, day.key),
      child: Card(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: _heatColor(context, day),
          ),
          padding: const EdgeInsets.all(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$dayNum',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              Text('Done: $completedCount/$total',
                  style: const TextStyle(fontSize: 10)),
              const SizedBox(height: 4),
              Wrap(
                spacing: 2,
                children: completedColors.take(4).map((id) {
                  final cat = _categoryById(state, id);
                  if (cat == null) return const SizedBox.shrink();
                  return Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _parseColor(cat.colorHex),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openEdit(BuildContext context, String dateKey) {
    context.push('/log/edit?date=$dateKey');
  }

  Color _parseColor(String hex) {
    final normalized = hex.replaceAll('#', '');
    final value = int.parse('FF$normalized', radix: 16);
    return Color(value);
  }

  Category? _categoryById(MonthState state, String id) {
    for (final c in state.categories) {
      if (c.category.id == id) return c.category;
    }
    return null;
  }
}
