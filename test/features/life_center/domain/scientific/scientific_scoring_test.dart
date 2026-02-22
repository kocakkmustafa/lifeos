import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/life_center/domain/models/scientific/scientific_domain_models.dart';
import 'package:lifeos/features/life_center/domain/services/life_center_scoring_service.dart';

void main() {
  group('Scientific Scoring Tests', () {
    final scoringService = LifeCenterScoringService();

    test('Should return 0 for empty profile', () {
      final profile = ScientificProfile.empty();
      final scores = scoringService.calculateScores(profile);
      expect(scores.lifeOsIndex, 0.0);
      expect(scores.isPartial, true);
    });

    test('Should calculate partial score correctly (e.g. only Energy & Freedom)', () {
      final answers = [
        // Freedom: Full score (40/40) -> 90
        for (int i=1; i<=10; i++) ScientificAnswer(questionId: 'cfpb_$i', value: 4, answeredAt: DateTime.now()),
        // Energy: Perfect Sleep (8h) and Exercise (300min)
        ScientificAnswer(questionId: 'sleep_hours', value: 8.0, answeredAt: DateTime.now()),
        ScientificAnswer(questionId: 'exercise_min', value: 300, answeredAt: DateTime.now()),
      ];
      
      final profile = ScientificProfile(
        answers: answers,
        results: [],
        version: 1,
        lastUpdated: DateTime.now(),
      );

      final scores = scoringService.calculateScores(profile);
      
      // Freedom Score: 10 + (40 * 2) = 90
      expect(scores.freedom, 90.0);
      
      // Energy Score: Sleep (100 * 0.6) + Exercise (100 * 0.4) = 100
      expect(scores.energy, 100.0);
      
      // Index Calculation (Dynamic Weights)
      // Only Freedom (0.25) and Energy (0.20) are present.
      // Weighted Sum: (90 * 0.25) + (100 * 0.20) = 22.5 + 20 = 42.5
      // Total Weight: 0.45
      // Expected Index: 42.5 / 0.45 = 94.44
      
      // However, we have a rule: "Only compute index if at least 3 dimensions exist"
      // Here only 2 dimensions (Freedom, Energy) exist.
      expect(scores.lifeOsIndex, 0.0); // Should be 0 due to insufficient data rule
    });
    
    test('Should calculate index when 3 dimensions exist', () {
      final answers = [
         // Freedom: 20/40 -> score 50 (10 + 20*2)
         for (int i=1; i<=10; i++) ScientificAnswer(questionId: 'cfpb_$i', value: 2, answeredAt: DateTime.now()),
         
         // Satisfaction: 20/35 (sum 20). ((20-5)/30)*100 = 50
         for (int i=1; i<=5; i++) ScientificAnswer(questionId: 'swls_$i', value: 4, answeredAt: DateTime.now()),
         
         // Growth: 3 items, val 5. Avg 5 -> 50
         ScientificAnswer(questionId: 'perma_e_1', value: 5, answeredAt: DateTime.now()),
         ScientificAnswer(questionId: 'perma_e_2', value: 5, answeredAt: DateTime.now()),
         ScientificAnswer(questionId: 'perma_m_1', value: 5, answeredAt: DateTime.now()),
         ScientificAnswer(questionId: 'perma_a_1', value: 5, answeredAt: DateTime.now()),
      ];
      
       final profile = ScientificProfile(
        answers: answers,
        results: [],
        version: 1,
        lastUpdated: DateTime.now(),
      );
      
      final scores = scoringService.calculateScores(profile);
      
      // Freedom (0.25), Satisfaction (0.10), Growth (0.10)
      // Scores: 50, 50, 50
      // Weighted Sum: (50*0.25) + (50*0.1) + (50*0.1) = 12.5 + 5 + 5 = 22.5
      // Total Weight: 0.45
      // Expected: 22.5 / 0.45 = 50.0
      
      expect(scores.lifeOsIndex, closeTo(50.0, 0.0001));
      expect(scores.isPartial, true); // Still missing others
    });

  });
  
  group('Versioning Logic', () {
      test('Should increment version', () async {
          // This would test repository logic, but here we test the model/logic assumption
          var profile = ScientificProfile.empty();
          expect(profile.version, 1);
          
          // Logic to update version would be in Repo, ensuring it starts at last + 1
      });
  });
}
