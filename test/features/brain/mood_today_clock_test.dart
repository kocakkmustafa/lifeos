import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';

MoodBrainController _controller() => MoodBrainController(
  BrainService(
    repo: InMemoryBrainRepository(),
    index: InMemorySemanticIndex(),
    ai: const LocalAiServiceStub(),
  ),
);

void main() {
  test('moodTodayProvider reads "today" from clockProvider', () async {
    final controller = _controller();
    final day1 = DateTime(2026, 3, 10, 9);
    await controller.submitMoodOnly(4, day1);

    final container = ProviderContainer(
      overrides: [
        moodBrainControllerProvider.overrideWithValue(controller),
        clockProvider.overrideWithValue(FixedClock(day1)),
      ],
    );
    addTearDown(container.dispose);

    expect((await container.read(moodTodayProvider.future))?.mood, 4);

    // Saat ertesi güne alınınca "bugün" girdisi yoktur.
    container.updateOverrides([
      moodBrainControllerProvider.overrideWithValue(controller),
      clockProvider.overrideWithValue(FixedClock(DateTime(2026, 3, 11, 9))),
    ]);
    expect(await container.read(moodTodayProvider.future), isNull);
  });
}
