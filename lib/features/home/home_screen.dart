import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/home/presentation/controllers/home_launchpad_viewmodel.dart';
import 'package:lifeos/features/home/presentation/widgets/animated_launchpad_card.dart';
import 'package:lifeos/features/home/presentation/widgets/daily_focus_widget.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeLaunchpadProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: MarbleBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(24, 48, 24, 24),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LifeOS',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -1,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Choose a dashboard to begin.',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Daily Focus — "One Big Thing" card
              if (!state.isLoading)
                const SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: DailyFocusWidget(),
                  ),
                ),

              if (state.isLoading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.white30),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverGrid.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.85,
                    children: [
                      AnimatedLaunchpadCard(
                        index: 0,
                        title: 'Health',
                        microStatus: state.healthMicroStatus,
                        icon: Icons.monitor_heart_outlined,
                        baseColor: const Color(0xFFE94E4E),
                        onTap: () => context.push('/health'),
                      ),
                      AnimatedLaunchpadCard(
                        index: 1,
                        title: 'Education',
                        microStatus: state.educationMicroStatus,
                        icon: Icons.school_outlined,
                        baseColor: const Color(0xFF457AED),
                        onTap: () => context.push('/education'),
                      ),
                      AnimatedLaunchpadCard(
                        index: 2,
                        title: 'Finance',
                        microStatus: state.financeMicroStatus,
                        icon: Icons.account_balance_wallet_outlined,
                        baseColor: const Color(0xFF34A853),
                        onTap: () => context.push('/finance'),
                      ),
                      AnimatedLaunchpadCard(
                        index: 3,
                        title: 'Life',
                        microStatus: state.lifeMicroStatus,
                        icon: Icons.spa_outlined,
                        baseColor: const Color(0xFFA159D7),
                        onTap: () => context.push('/life-dashboard'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
