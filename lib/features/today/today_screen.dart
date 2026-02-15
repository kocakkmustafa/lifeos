import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'domain/aggregators/daily_aggregator.dart';
import 'presentation/widgets/today_health_card.dart';
import 'presentation/widgets/today_education_card.dart';
import 'presentation/widgets/today_finance_card.dart';
import 'presentation/widgets/today_life_card.dart';
import 'presentation/widgets/marble_background.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyAsync = ref.watch(dailySummaryProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Today',
            style:
                TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: MarbleBackground(
        child: SafeArea(
          child: dailyAsync.when(
            loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white30)),
            error: (err, stack) => Center(
                child: Text('Error: $err',
                    style: const TextStyle(color: Colors.redAccent))),
            data: (summary) {
              return SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                child: Column(
                  children: [
                    // 1. Health Card — now self-contained ConsumerWidget
                    const TodayHealthCard(),
                    const SizedBox(height: 16),

                    // 2. Education Card — now self-contained ConsumerWidget
                    const TodayEducationCard(),
                    const SizedBox(height: 16),

                    // 3. Finance Card — now self-contained ConsumerWidget
                    const TodayFinanceCard(),
                    const SizedBox(height: 16),

                    // 4. Life Center — now self-contained ConsumerWidget
                    const TodayLifeCard(),

                    const SizedBox(height: 32),
                    Text(
                      "Focus on execution. Tomorrow is a new day.",
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 12,
                          fontStyle: FontStyle.italic),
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
