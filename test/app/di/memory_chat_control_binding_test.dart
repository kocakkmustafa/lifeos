// L2-096 — a change made in the chat shows on the memory screen at once:
// the binding reads the screen's providers again after every write.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/memory_chat_control_binding.dart';
import 'package:lifeos/application/memory/memory_chat_control.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/domain/memory/memory_command.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Service extends MemoryFactsService {
  final facts = <MemoryFact>[
    const MemoryFact(id: 'a', content: 'Kahve sevmiyor', addedAt: 't'),
    const MemoryFact(id: 'b', content: 'Ankara’da yaşıyor', addedAt: 't'),
  ];

  @override
  List<MemoryFact> all() => List.of(facts);

  @override
  List<MemoryFact>? snapshotIfAvailable() => List.of(facts);

  @override
  Future<bool> delete(String id, {String? onlyScope}) async {
    facts.removeWhere((f) => f.id == id);
    return true;
  }

  @override
  Future<int> removeDerivedWithSensitive(String sensitive) async => 0;
}

void main() {
  late _Service svc;
  late ProviderContainer c;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    svc = _Service();
    c = ProviderContainer(
      overrides: [memoryFactsServiceProvider.overrideWithValue(svc)],
    );
    addTearDown(c.dispose);
  });

  test('a forget from the chat leaves the screen list at once', () async {
    expect(c.read(memoryFactsProvider), hasLength(2));
    final r = await c
        .read(memoryChatControlProvider)
        .handle(const ForgetMemory('kahve'), confirmedId: 'a');
    expect(r.kind, MemoryReplyKind.done);
    expect(c.read(memoryFactsProvider).map((f) => f.id), ['b']);
  });

  test('switches from the chat are the screen switches', () async {
    expect(await c.read(memoryLearningProvider.future), isTrue);
    expect(await c.read(memoryCategoryPreferencesProvider.future), isEmpty);
    final control = c.read(memoryChatControlProvider);
    await control.handle(const SwitchMemory(on: false));
    await control.handle(const SwitchMemory(on: true, category: 'health'));
    expect(await c.read(memoryLearningProvider.future), isFalse);
    expect(await c.read(memoryCategoryPreferencesProvider.future), {'health'});
    expect(await c.read(memoryUnansweredCategoriesProvider.future), {
      'finance',
      'relationships',
    });
  });
}
