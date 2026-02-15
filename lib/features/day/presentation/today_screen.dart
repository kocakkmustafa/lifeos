import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/providers.dart';
import 'widgets/health_card.dart';
import 'widgets/education_card.dart';
import 'widgets/finance_card.dart';
import 'widgets/life_card.dart';
import 'widgets/marble_background.dart';

class TodayScreenV2 extends ConsumerWidget {
  const TodayScreenV2({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Current day ID is managed by the controller/provider
    final snapshotAsync = ref.watch(dayControllerProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const MarbleBackground(),
          SafeArea(
            child: snapshotAsync.when(
              data: (snapshot) {
                return RefreshIndicator(
                  onRefresh: () async {
                      // Trigger sync or refresh
                      // ref.read(dayRepositoryProvider).syncEvents();
                      // ref.invalidate(dailySnapshotProvider(dayId));
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const _Header(),
                      const SizedBox(height: 24),
                      HealthCard(snapshot: snapshot.health, dayId: snapshot.dayId),
                      const SizedBox(height: 16),
                      EducationCard(snapshot: snapshot.education, dayId: snapshot.dayId),
                      const SizedBox(height: 16),
                      FinanceCard(snapshot: snapshot.finance, dayId: snapshot.dayId),
                      const SizedBox(height: 16),
                      LifeCard(snapshot: snapshot.life, dayId: snapshot.dayId),
                      const SizedBox(height: 32),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(color: Colors.white))),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Basic date header
    final now = DateTime.now(); // Should come from snapshot date ideally
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "TODAY",
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "${now.day} ${now.month} ${now.year}", // Use intl for proper format later
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        // Settings/Profile button
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.settings, color: Colors.white),
        ),
      ],
    );
  }
}
