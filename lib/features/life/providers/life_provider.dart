import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/features/finance/providers/finance_provider.dart';
import 'package:lifeos/features/life/domain/services/life_compute_service.dart';

const _uuid = Uuid();

class LifeState {
  final bool isLoading;
  final List<LifeVision> visions;
  final List<CharacterTrait> traits;
  final List<LifeProject> projects;
  final List<LifeLog> logs;

  // Composite Scores (Meta-Dashboard)
  final LifeMetric lifeSatisfaction;
  final LifeMetric disciplineIndex;
  final LifeMetric growthIndex;
  final LifeMetric freedomScore;
  final LifeMetric energyBalance;
  final LifeMetric alignmentScore;
  final double financialRunwayMonths;

  LifeState({
    this.isLoading = true,
    this.visions = const [],
    this.traits = const [],
    this.projects = const [],
    this.logs = const [],
    // Default zero/empty metrics
    LifeMetric? lifeSatisfaction,
    LifeMetric? disciplineIndex,
    LifeMetric? growthIndex,
    LifeMetric? freedomScore,
    LifeMetric? energyBalance,
    LifeMetric? alignmentScore,
    this.financialRunwayMonths = 0.0,
  })  : lifeSatisfaction = lifeSatisfaction ??
            LifeMetric(label: 'Life Satisfaction', value: 0),
        disciplineIndex =
            disciplineIndex ?? LifeMetric(label: 'Discipline', value: 0),
        growthIndex = growthIndex ?? LifeMetric(label: 'Growth', value: 0),
        freedomScore = freedomScore ?? LifeMetric(label: 'Freedom', value: 0),
        energyBalance = energyBalance ?? LifeMetric(label: 'Energy', value: 0),
        alignmentScore =
            alignmentScore ?? LifeMetric(label: 'Alignment', value: 0);

  LifeState copyWith({
    bool? isLoading,
    List<LifeVision>? visions,
    List<CharacterTrait>? traits,
    List<LifeProject>? projects,
    List<LifeLog>? logs,
    LifeMetric? lifeSatisfaction,
    LifeMetric? disciplineIndex,
    LifeMetric? growthIndex,
    LifeMetric? freedomScore,
    LifeMetric? energyBalance,
    LifeMetric? alignmentScore,
    double? financialRunwayMonths,
  }) {
    return LifeState(
      isLoading: isLoading ?? this.isLoading,
      visions: visions ?? this.visions,
      traits: traits ?? this.traits,
      projects: projects ?? this.projects,
      logs: logs ?? this.logs,
      lifeSatisfaction: lifeSatisfaction ?? this.lifeSatisfaction,
      disciplineIndex: disciplineIndex ?? this.disciplineIndex,
      growthIndex: growthIndex ?? this.growthIndex,
      freedomScore: freedomScore ?? this.freedomScore,
      energyBalance: energyBalance ?? this.energyBalance,
      alignmentScore: alignmentScore ?? this.alignmentScore,
      financialRunwayMonths:
          financialRunwayMonths ?? this.financialRunwayMonths,
    );
  }
}

class LifeNotifier extends Notifier<LifeState> {
  @override
  LifeState build() {
    // Listen to Finance updates
    ref.listen(portfolioProvider, (prev, next) {
      next.whenData((portfolio) {
        if (!state.isLoading) {
          final netWorth = portfolio.netWorth;
          final fScore = LifeComputeService.computeFreedomScore(netWorth);
          final runway = LifeComputeService.computeFinancialRunway(netWorth);

          state = state.copyWith(
            freedomScore: LifeMetric(
                label: 'Freedom',
                value: fScore,
                trend: portfolio.monthlyGrowthPercent),
            financialRunwayMonths: runway,
          );
        }
      });
    });

    _loadInitialData();
    return LifeState();
  }

  Future<void> _loadInitialData() async {
    // Simulate API/DB delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Generate Mock Data
    final mockVisions = _generateMockVisions();
    final mockTraits = _generateMockTraits();
    final mockProjects = _generateMockProjects();

    // Mock calculations for scores
    // In real app, these would aggregate data from Health, Education, Finance etc.
    final satisfaction =
        LifeMetric(label: 'Satisfaction', value: 7.8, trend: 0.2);
    final discipline = LifeMetric(label: 'Discipline', value: 6.5, trend: -0.1);
    final growth = LifeMetric(label: 'Growth', value: 8.2, trend: 0.5);

    // Initial Finance Data
    // We try to get value if available, else default to 0
    double netWorth = 0;
    double monthlyGrowth = 0;

    // Safely read portfolio
    try {
      final portfolio = await ref.read(portfolioProvider.future);
      netWorth = portfolio.netWorth;
      monthlyGrowth = portfolio.monthlyGrowthPercent;
    } catch (e) {
      // Handle error or ignore for initial load
    }

    final fScore = LifeComputeService.computeFreedomScore(netWorth);
    final fRunway = LifeComputeService.computeFinancialRunway(netWorth);

    final freedom =
        LifeMetric(label: 'Freedom', value: fScore, trend: monthlyGrowth);
    final energy = LifeMetric(label: 'Energy', value: 7.0, trend: 0.0);
    final alignment = LifeMetric(label: 'Alignment', value: 8.5, trend: 0.3);

    state = state.copyWith(
      isLoading: false,
      visions: mockVisions,
      traits: mockTraits,
      projects: mockProjects,
      lifeSatisfaction: satisfaction,
      disciplineIndex: discipline,
      growthIndex: growth,
      freedomScore: freedom,
      energyBalance: energy,
      alignmentScore: alignment,
      financialRunwayMonths: fRunway,
    );
  }

  List<LifeVision> _generateMockVisions() {
    return [
      LifeVision(
        id: _uuid.v4(),
        timeframe: VisionTimeframe.year3,
        desiredIncome: 120000,
        desiredLocation: 'Lisbon, Portugal',
        desiredLifestyle:
            'Remote work, daily surfing, financially independent.',
        successMetrics: [
          '\$10k/mo passive income',
          'C1 Portuguese',
          'Body fat < 15%'
        ],
        pillarDescriptions: {
          LifeArea.wealth: 'Complete financial independence through SaaS.',
          LifeArea.health: 'Peak physical condition, able to run marathon.',
        },
      ),
    ];
  }

  List<CharacterTrait> _generateMockTraits() {
    return [
      CharacterTrait(
          id: _uuid.v4(),
          name: 'Discipline',
          description: 'Ability to do hard things.',
          currentLevel: 6,
          targetLevel: 9),
      CharacterTrait(
          id: _uuid.v4(),
          name: 'Stoicism',
          description: 'Emotional regulation.',
          currentLevel: 4,
          targetLevel: 8),
      CharacterTrait(
          id: _uuid.v4(),
          name: 'Leadership',
          description: 'Inspiring others.',
          currentLevel: 7,
          targetLevel: 9),
    ];
  }

  List<LifeProject> _generateMockProjects() {
    return [
      LifeProject(
          id: _uuid.v4(),
          title: 'Launch LifeOS',
          category: ProjectCategory.career,
          progress: 0.7,
          deadline: DateTime.now().add(const Duration(days: 60))),
      LifeProject(
          id: _uuid.v4(),
          title: 'Marathon Training',
          category: ProjectCategory.body,
          progress: 0.3,
          deadline: DateTime.now().add(const Duration(days: 120))),
    ];
  }

  // Method to update generic metric (for connected modules to push data)
  void updateMetric(String label, double value) {
    // Logic to find and update specific metric
  }
}

final lifeProvider = NotifierProvider<LifeNotifier, LifeState>(() {
  return LifeNotifier();
});
