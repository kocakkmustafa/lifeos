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

/// SM-2 simplified interval multipliers.
const _kEasyMultiplier = 2.5;
const _kMediumMultiplier = 1.5;
const _kHardMultiplier = 0.5;
const _kMinIntervalDays = 1;

class FlashcardScreen extends ConsumerWidget {
  const FlashcardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardsAsync = ref.watch(flashcardsListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Flashcardlar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.school_outlined),
            tooltip: 'Calisma modu',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const _StudyModeScreen(),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.tertiary,
        onPressed: () => _showAddFlashcardDialog(context, ref),
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: SafeArea(
        child: cardsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
          data: (cards) {
            if (cards.isEmpty) {
              return Center(
                child: Text(
                  'Henuz flashcard yok.\n+ butonuyla ekle.',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: cards.length,
              itemBuilder: (context, i) => _FlashcardTile(card: cards[i]),
            );
          },
        ),
      ),
    );
  }

  void _showAddFlashcardDialog(BuildContext context, WidgetRef ref) {
    final frontCtl = TextEditingController();
    final backCtl = TextEditingController();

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
            Text('Yeni Flashcard', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: frontCtl,
              autofocus: true,
              maxLines: 2,
              decoration: const InputDecoration(hintText: 'On yuz (soru)'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: backCtl,
              maxLines: 2,
              decoration: const InputDecoration(hintText: 'Arka yuz (cevap)'),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  if (frontCtl.text.isEmpty || backCtl.text.isEmpty) return;
                  final userId =
                      await ref.read(currentUserIdProvider.future);
                  final now = DateTime.now().toUtc();
                  await ref.read(educationDaoProvider).insertFlashcard(
                        FlashcardsCompanion.insert(
                          userId: userId,
                          front: frontCtl.text,
                          back: backCtl.text,
                          intervalDays: const Value(1),
                          easeFactor: const Value(2.5),
                          nextReviewAt: now,
                          createdAt: now,
                        ),
                      );
                  ref.invalidate(flashcardsListProvider);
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

/// List tile showing a flashcard's front text and last review info.
class _FlashcardTile extends StatelessWidget {
  const _FlashcardTile({required this.card});

  final Flashcard card;

  @override
  Widget build(BuildContext context) {
    final isDue = card.nextReviewAt.isBefore(DateTime.now().toUtc());

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        active: isDue,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.front, style: AppTextStyles.bodyLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Aralik: ${card.intervalDays} gun',
                    style: AppTextStyles.labelSmall,
                  ),
                ],
              ),
            ),
            if (isDue)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Tekrar',
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.warning),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen study mode with flip animation and rating.
class _StudyModeScreen extends ConsumerStatefulWidget {
  const _StudyModeScreen();

  @override
  ConsumerState<_StudyModeScreen> createState() => _StudyModeScreenState();
}

class _StudyModeScreenState extends ConsumerState<_StudyModeScreen> {
  List<Flashcard> _cards = [];
  int _currentIndex = 0;
  bool _showBack = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDueCards();
  }

  Future<void> _loadDueCards() async {
    final userId = await ref.read(currentUserIdProvider.future);
    if (userId < 0) {
      setState(() => _loading = false);
      return;
    }
    final dao = ref.read(educationDaoProvider);
    final cards = await dao.getDueFlashcards(userId, DateTime.now().toUtc());
    setState(() {
      _cards = cards;
      _loading = false;
    });
  }

  void _rateCard(String difficulty) async {
    if (_currentIndex >= _cards.length) return;
    final card = _cards[_currentIndex];
    final currentInterval = card.intervalDays;
    final currentEase = card.easeFactor;

    int newInterval;
    double newEase;

    switch (difficulty) {
      case 'easy':
        newInterval = (currentInterval * _kEasyMultiplier).round();
        newEase = (currentEase + 0.15).clamp(1.3, 3.0);
      case 'medium':
        newInterval = (currentInterval * _kMediumMultiplier).round();
        newEase = currentEase;
      case 'hard':
        newInterval =
            (currentInterval * _kHardMultiplier).round().clamp(_kMinIntervalDays, 365);
        newEase = (currentEase - 0.2).clamp(1.3, 3.0);
      default:
        return;
    }

    final now = DateTime.now().toUtc();
    final nextReview = now.add(Duration(days: newInterval));

    final dao = ref.read(educationDaoProvider);

    // Update flashcard
    await dao.updateFlashcard(
      FlashcardsCompanion(
        id: Value(card.id),
        userId: Value(card.userId),
        front: Value(card.front),
        back: Value(card.back),
        intervalDays: Value(newInterval),
        easeFactor: Value(newEase),
        nextReviewAt: Value(nextReview),
        createdAt: Value(card.createdAt),
      ),
    );

    // Log review
    await dao.insertReview(
      FlashcardReviewsCompanion.insert(
        flashcardId: card.id,
        difficulty: difficulty,
        reviewedAt: now,
      ),
    );

    setState(() {
      _showBack = false;
      _currentIndex++;
    });
    ref.invalidate(flashcardsListProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Calisma Modu')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _cards.isEmpty || _currentIndex >= _cards.length
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_outline,
                            color: AppColors.primary, size: 64),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _cards.isEmpty
                              ? 'Tekrar edilecek kart yok.'
                              : 'Tum kartlar tamamlandi!',
                          style: AppTextStyles.bodyLarge,
                        ),
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      children: [
                        // Progress indicator
                        Text(
                          '${_currentIndex + 1} / ${_cards.length}',
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Card with flip
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _showBack = !_showBack),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: child,
                                );
                              },
                              child: GlassCard(
                                key: ValueKey<bool>(_showBack),
                                active: _showBack,
                                padding: const EdgeInsets.all(AppSpacing.xl),
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _showBack ? 'CEVAP' : 'SORU',
                                        style: AppTextStyles.labelSmall
                                            .copyWith(
                                          color: _showBack
                                              ? AppColors.primary
                                              : AppColors.secondary,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.lg),
                                      Text(
                                        _showBack
                                            ? _cards[_currentIndex].back
                                            : _cards[_currentIndex].front,
                                        style: AppTextStyles.titleLarge,
                                        textAlign: TextAlign.center,
                                      ),
                                      if (!_showBack) ...[
                                        const SizedBox(height: AppSpacing.lg),
                                        Text(
                                          'Cevabi gormek icin dokun',
                                          style: AppTextStyles.bodySmall,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        // Rating buttons (visible only when back is shown)
                        if (_showBack)
                          Row(
                            children: [
                              Expanded(
                                child: _RateButton(
                                  label: 'Zor',
                                  color: AppColors.danger,
                                  onPressed: () => _rateCard('hard'),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: _RateButton(
                                  label: 'Orta',
                                  color: AppColors.warning,
                                  onPressed: () => _rateCard('medium'),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: _RateButton(
                                  label: 'Kolay',
                                  color: AppColors.primary,
                                  onPressed: () => _rateCard('easy'),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
      ),
    );
  }
}

class _RateButton extends StatelessWidget {
  const _RateButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTextStyles.titleSmall.copyWith(color: color),
          ),
        ),
      ),
    );
  }
}
