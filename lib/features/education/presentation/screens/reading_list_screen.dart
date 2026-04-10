import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../providers/education_providers.dart';

/// Filtered books by status tab.
final _statusFilterProvider = StateProvider<String>((ref) => 'all');

final _filteredBooksProvider = FutureProvider<List<Book>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  final status = ref.watch(_statusFilterProvider);
  final dao = ref.watch(educationDaoProvider);
  if (status == 'all') return dao.getBooks(userId);
  return dao.getBooksByStatus(userId, status);
});

class ReadingListScreen extends ConsumerWidget {
  const ReadingListScreen({super.key});

  static const _statusTabs = <String, String>{
    'all': 'Tumu',
    'toRead': 'Okunacak',
    'reading': 'Okuyor',
    'completed': 'Bitti',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsync = ref.watch(_filteredBooksProvider);
    final activeStatus = ref.watch(_statusFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Okuma Listesi')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.secondary,
        onPressed: () => _showAddBookDialog(context, ref),
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Status filter tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: _statusTabs.entries.map((entry) {
                  final isActive = activeStatus == entry.key;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: FilterChip(
                      selected: isActive,
                      label: Text(entry.value),
                      labelStyle: AppTextStyles.bodySmall.copyWith(
                        color: isActive
                            ? AppColors.background
                            : AppColors.textSecondary,
                      ),
                      backgroundColor: AppColors.surfaceLow,
                      selectedColor: AppColors.secondary,
                      side: BorderSide(
                        color: isActive
                            ? AppColors.secondary
                            : AppColors.borderSubtle,
                      ),
                      onSelected: (_) => ref
                          .read(_statusFilterProvider.notifier)
                          .state = entry.key,
                    ),
                  );
                }).toList(),
              ),
            ),
            // Book list
            Expanded(
              child: booksAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Hata: $e')),
                data: (books) {
                  if (books.isEmpty) {
                    return Center(
                      child: Text(
                        'Henuz kitap yok.\n+ butonuyla ekle.',
                        style: AppTextStyles.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: books.length,
                    itemBuilder: (context, i) =>
                        _BookCard(book: books[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddBookDialog(BuildContext context, WidgetRef ref) {
    final titleCtl = TextEditingController();
    final authorCtl = TextEditingController();
    final genreCtl = TextEditingController();
    final pagesCtl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: AppSpacing.lg,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Yeni Kitap', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: titleCtl,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Kitap adi'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: authorCtl,
              decoration: const InputDecoration(hintText: 'Yazar'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: genreCtl,
              decoration: const InputDecoration(hintText: 'Tur'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: pagesCtl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: 'Toplam sayfa'),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  if (titleCtl.text.isEmpty) return;
                  final userId =
                      await ref.read(currentUserIdProvider.future);
                  await ref.read(educationDaoProvider).insertBook(
                        BooksCompanion.insert(
                          userId: userId,
                          title: titleCtl.text,
                          author: Value(authorCtl.text),
                          genre: Value(genreCtl.text),
                          totalPages:
                              Value(int.tryParse(pagesCtl.text) ?? 0),
                          status: const Value('toRead'),
                          currentPage: const Value(0),
                          createdAt: DateTime.now().toUtc(),
                        ),
                      );
                  ref.invalidate(_filteredBooksProvider);
                  ref.invalidate(booksListProvider);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Ekle'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookCard extends ConsumerWidget {
  const _BookCard({required this.book});

  final Book book;

  Color get _statusColor {
    switch (book.status) {
      case 'reading':
        return AppColors.secondary;
      case 'completed':
        return AppColors.primary;
      default:
        return AppColors.textTertiary;
    }
  }

  String get _statusLabel {
    switch (book.status) {
      case 'toRead':
        return 'Okunacak';
      case 'reading':
        return 'Okuyor';
      case 'completed':
        return 'Bitti';
      default:
        return book.status;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalPages = book.totalPages;
    final currentPage = book.currentPage;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(book.title, style: AppTextStyles.bodyLarge),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _statusLabel,
                    style: AppTextStyles.labelSmall
                        .copyWith(color: _statusColor),
                  ),
                ),
              ],
            ),
            if (book.author.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(book.author, style: AppTextStyles.bodySmall),
            ],
            if (book.status == 'reading' && totalPages > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: SliderTheme(
                      data: SliderThemeData(
                        activeTrackColor: AppColors.secondary,
                        inactiveTrackColor: AppColors.surfaceMedium,
                        thumbColor: AppColors.secondary,
                        overlayColor:
                            AppColors.secondary.withValues(alpha: 0.2),
                        trackHeight: 4,
                      ),
                      child: Slider(
                        value: currentPage.toDouble(),
                        max: totalPages.toDouble(),
                        onChanged: (v) async {
                          await ref.read(educationDaoProvider).updateBook(
                                BooksCompanion(
                                  id: Value(book.id),
                                  userId: Value(book.userId),
                                  title: Value(book.title),
                                  status: Value(book.status),
                                  currentPage: Value(v.round()),
                                  createdAt: Value(book.createdAt),
                                ),
                              );
                          ref.invalidate(_filteredBooksProvider);
                          ref.invalidate(booksListProvider);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '$currentPage/$totalPages',
                    style: AppTextStyles.labelSmall,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
