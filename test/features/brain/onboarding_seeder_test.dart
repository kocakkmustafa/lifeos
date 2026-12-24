import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/onboarding_seeder.dart';

void main() {
  final now = DateTime(2026, 6, 1);

  test('boş anket → boş', () {
    expect(const OnboardingAnswers().isEmpty, isTrue);
    expect(seedFromOnboarding(const OnboardingAnswers(), now: now), isEmpty);
  });

  test('sağlık varlıkları → entity/health hücreleri', () {
    final cells = seedFromOnboarding(
      const OnboardingAnswers(
        diseases: ['Astım'],
        allergies: ['Polen', 'Fıstık'],
        medications: ['Ventolin'],
        supplements: ['D vitamini'],
      ),
      now: now,
    );
    expect(cells.length, 5);
    expect(cells.every((c) => c.family == CellFamily.entity), isTrue);
    expect(cells.every((c) => c.domain == LifeDomain.health), isTrue);
    expect(cells.every((c) => c.provenance == Provenance.userStated), isTrue);
    final kinds = cells.map((c) => c.kind).toList();
    expect(
      kinds,
      containsAll(['disease', 'allergy', 'medication', 'supplement']),
    );
    expect(cells.firstWhere((c) => c.kind == 'disease').label, 'Astım');
  });

  test('şu-anki-ben / hayalimdeki-ben → concept hücreleri', () {
    final cells = seedFromOnboarding(
      const OnboardingAnswers(
        currentSelf: 'Yorgun ve dağınık',
        dreamSelf: 'Disiplinli ve enerjik',
      ),
      now: now,
    );
    final concepts = cells
        .where((c) => c.family == CellFamily.concept)
        .toList();
    expect(concepts.length, 2);
    expect(
      concepts.firstWhere((c) => c.kind == 'current_self').label,
      'Yorgun ve dağınık',
    );
    expect(
      concepts.firstWhere((c) => c.kind == 'dream_self').label,
      'Disiplinli ve enerjik',
    );
  });

  test('hedefler → goal hücreleri (somut+soyut)', () {
    final cells = seedFromOnboarding(
      const OnboardingAnswers(
        goals: ['Maraton koşmak', 'Yalan söylemeyi bırakmak'],
      ),
      now: now,
    );
    final goals = cells.where((c) => c.family == CellFamily.goal).toList();
    expect(goals.length, 2);
    expect(goals.every((c) => c.kind == 'stated_goal'), isTrue);
  });

  test('boş/whitespace girişler elenir', () {
    final cells = seedFromOnboarding(
      const OnboardingAnswers(
        diseases: ['', '  '],
        goals: ['Gerçek hedef', ''],
        currentSelf: '   ',
      ),
      now: now,
    );
    expect(cells.length, 1); // yalnız 'Gerçek hedef'
    expect(cells.single.kind, 'stated_goal');
  });
}
