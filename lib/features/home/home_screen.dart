import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'domain/aggregators/strategic_aggregator.dart';
import 'presentation/widgets/cards/finance_glass_card.dart';
import 'presentation/widgets/cards/health_glass_card.dart';
import 'presentation/widgets/cards/education_glass_card.dart';
import 'presentation/widgets/cards/life_center_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _expandedCardId;

  void _onExpand(String cardId) {
    setState(() {
      // Toggle: if clicking same card, collapse it. Else expand new one.
      if (_expandedCardId == cardId) {
        _expandedCardId = null;
      } else {
        _expandedCardId = cardId;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final strategicAsync = ref.watch(strategicSummaryProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115), // Deep dark background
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
        child: strategicAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: Colors.white30)),
          error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.redAccent))),
          data: (strategicSummary) => SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    // 1. Finance Card
                    FinanceGlassCard(
                      data: strategicSummary.finance,
                      isExpanded: _expandedCardId == 'finance',
                      onExpand: () => _onExpand('finance'),
                    ),
                    const SizedBox(height: 16),

                    // 2. Health Card
                    HealthGlassCard(
                      data: strategicSummary.health,
                      isExpanded: _expandedCardId == 'health',
                      onExpand: () => _onExpand('health'),
                    ),
                    const SizedBox(height: 16),

                    // 3. Education Card
                    EducationGlassCard(
                      data: strategicSummary.education,
                      isExpanded: _expandedCardId == 'education',
                      onExpand: () => _onExpand('education'),
                    ),
                    const SizedBox(height: 16),

                    // 4. Life Center Card
                    LifeCenterCard(
                      data: strategicSummary.life,
                      isExpanded: _expandedCardId == 'life',
                      onExpand: () => _onExpand('life'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

