import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'presentation/controllers/home_launchpad_viewmodel.dart';
import 'presentation/widgets/animated_launchpad_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeLaunchpadProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.5,
            colors: [
              Color(0xFF1A1D24),
              Color(0xFF0F1115),
            ],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LifeOS',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Choose a dashboard to begin.',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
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
