import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/drawer/app_drawer.dart';
import 'domain/aggregators/daily_aggregator.dart';
import 'presentation/widgets/today_health_card.dart';
import 'presentation/widgets/today_education_card.dart';
import 'presentation/widgets/today_finance_card.dart';
import 'presentation/widgets/today_life_card.dart';
import 'domain/models/daily_models.dart';

import 'presentation/widgets/marble_background.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyAsync = ref.watch(dailySummaryProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent, // Transparent for Marble
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Today', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: MarbleBackground(
        child: SafeArea(
          child: dailyAsync.when(
            loading: () => const Center(child: CircularProgressIndicator(color: Colors.white30)),
            error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.redAccent))),
            data: (DailySummary summary) {
                  // Determine if summary is valid (it should be non-null in data state, but let's be safe if provider can return null)

                  return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  child: Column(
                    children: [
                      // 1. Health Card (Priority #1)
                      TodayHealthCard(data: summary.health),
                      const SizedBox(height: 16),

                      // 2. Education Card
                      TodayEducationCard(data: summary.education),
                      const SizedBox(height: 16),

                      // 3. Finance Card
                      TodayFinanceCard(data: summary.finance),
                      const SizedBox(height: 16),

                      // 4. Life Center (Alignment Score)
                      TodayLifeCard(data: summary.life),
                      
                      const SizedBox(height: 32),
                      // Optional footer
                      Text(
                        "Focus on execution. Tomorrow is a new day.",
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 12, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                );
                },
              ),
        ),
      ),
    );
  }
}

