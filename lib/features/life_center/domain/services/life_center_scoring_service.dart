import '../models/scientific/scientific_domain_models.dart';
// No, ScientificScores should be defined here or in domain models.
// Let's define ScientificScores here or in the file.

class ScientificScores {
  final double? freedom;
  final double? satisfaction;
  final double? discipline;
  final double? alignment;
  final double? growth;
  final double? energy;
  
  final double lifeOsIndex;
  final bool isPartial;

  const ScientificScores({
    this.freedom,
    this.satisfaction,
    this.discipline,
    this.alignment,
    this.growth,
    this.energy,
    required this.lifeOsIndex,
    required this.isPartial,
  });
}

class LifeCenterScoringService {
  
  ScientificScores calculateScores(ScientificProfile profile) {
    final answers = profile.answerMap; // Use helper from domain model

    // 1. Calculate Individual Dimensions (return null if insufficient data)
    final freedom = _calculateFreedom(answers);
    final satisfaction = _calculateSatisfaction(answers);
    final discipline = _calculateDiscipline(answers);
    final alignment = _calculateAlignment(answers);
    final growth = _calculateGrowth(answers);
    final energy = _calculateEnergy(answers);

    // 2. Calculate LifeOS Index (Dynamic Weighting)
    double weightedSum = 0;
    double totalWeight = 0;
    int presentDimensions = 0;

    // Weights
    // Freedom: 0.25 
    // Energy: 0.20 
    // Discipline: 0.15 
    // Alignment: 0.20 
    // Growth: 0.10 
    // Satisfaction: 0.10 

    if (freedom != null) { weightedSum += freedom * 0.25; totalWeight += 0.25; presentDimensions++; }
    if (energy != null) { weightedSum += energy * 0.20; totalWeight += 0.20; presentDimensions++; }
    if (discipline != null) { weightedSum += discipline * 0.15; totalWeight += 0.15; presentDimensions++; }
    if (alignment != null) { weightedSum += alignment * 0.20; totalWeight += 0.20; presentDimensions++; }
    if (growth != null) { weightedSum += growth * 0.10; totalWeight += 0.10; presentDimensions++; }
    if (satisfaction != null) { weightedSum += satisfaction * 0.10; totalWeight += 0.10; presentDimensions++; }

    double index = 0.0;
    if (totalWeight > 0) {
      index = (weightedSum / totalWeight).clamp(0.0, 100.0);
    }
    
    // Rule: Only compute index if at least 3 dimensions exist
    if (presentDimensions < 3) {
      index = 0.0;
    }

    return ScientificScores(
      freedom: freedom,
      satisfaction: satisfaction,
      discipline: discipline,
      alignment: alignment,
      growth: growth,
      energy: energy,
      lifeOsIndex: index,
      isPartial: presentDimensions < 6,
    );
  }

  // ─── 1. FREEDOM (CFPB) ───────────────────────────────────────────────────────
  double? _calculateFreedom(Map<String, dynamic> answers) {
    int sum = 0;
    int count = 0;
    
    for (int i = 1; i <= 10; i++) {
      final val = answers['cfpb_$i'];
      if (val != null && val is int) {
         sum += (val);
         count++;
      }
    }
    
    if (count < 8) return null;

    // Direct lookup map (simplified) for sum 0-40 -> Score 0-100
    return (10.0 + (sum * 2.0)).clamp(0.0, 100.0);
  }

  // ─── 2. SATISFACTION (SWLS) ──────────────────────────────────────────────────
  double? _calculateSatisfaction(Map<String, dynamic> answers) {
    int sum = 0;
    int count = 0;
    for (int i = 1; i <= 5; i++) {
        final val = answers['swls_$i'];
        if (val != null) { sum += (val as int); count++; }
    }
    if (count < 5) return null;

    return ((sum - 5) / 30 * 100).clamp(0.0, 100.0);
  }

  // ─── 3. DISCIPLINE (BSCS) ────────────────────────────────────────────────────
  double? _calculateDiscipline(Map<String, dynamic> answers) {
    int sum = 0;
    int count = 0;
    // Check 13 items
    for (int i = 1; i <= 13; i++) {
       final val = answers['bscs_$i'];
       if (val != null) { sum += (val as int); count++; }
    }

    // Allow partial (Short form is 6 items).
    if (count >= 6) {
       double avg = sum / count;
       return ((avg - 1) / 4 * 100).clamp(0.0, 100.0);
    }
    return null;
  }

  // ─── 4. ALIGNMENT (VLQ) ──────────────────────────────────────────────────────
  double? _calculateAlignment(Map<String, dynamic> answers) {
      double totalScore = 0;
      int pairCount = 0;
      
      final domains = ['family', 'work', 'health', 'edu'];
      for (var d in domains) {
          final imp = answers['vlq_${d}_imp'];
          final con = answers['vlq_${d}_con'];
          if (imp != null && con != null) {
              totalScore += (imp as int) * (con as int); // Max 100
              pairCount++;
          }
      }
      
      if (pairCount == 0) return null;
      return (totalScore / pairCount).clamp(0.0, 100.0);
  }

  // ─── 5. GROWTH (PERMA) ───────────────────────────────────────────────────────
  double? _calculateGrowth(Map<String, dynamic> answers) {
      double sum = 0;
      int count = 0;
      
      final ids = ['perma_e_1', 'perma_e_2', 'perma_m_1', 'perma_a_1'];
      for (var id in ids) {
         final val = answers[id];
         if (val != null) { sum += (val as int); count++; }
      }
      
      if (count < 3) return null;
      return ((sum / count) * 10).clamp(0.0, 100.0);
  }

  // ─── 6. ENERGY (Sleep/Act) ───────────────────────────────────────────────────
  double? _calculateEnergy(Map<String, dynamic> answers) {
     final sleep = answers['sleep_hours'];
     final exercise = answers['exercise_min'];
     
     if (sleep == null && exercise == null) return null;
     
     double score = 0;
     double weight = 0;
     
     if (sleep != null) {
         double h = (sleep is num) ? sleep.toDouble() : 0.0;
         double sScore = 0;
         if (h >= 7 && h <= 9) sScore = 100;
         else if (h >= 6) sScore = 80;
         else if (h >= 5) sScore = 50;
         else sScore = 20;
         
         score += sScore * 0.6; // Sleep is 60%
         weight += 0.6;
     }
     
     if (exercise != null) {
         int m = (exercise is num) ? exercise.toInt() : 0;
         double eScore = (m / 150 * 100).clamp(0.0, 100.0); // 150min benchmark
         score += eScore * 0.4;
         weight += 0.4;
     }

     return weight == 0 ? 0 : (score / weight);
  }
}
