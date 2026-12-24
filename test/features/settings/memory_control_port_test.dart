// L2-096 — the chat's memory control reaches the same stores as the memory
// screen: forget is the screen's delete, a category off removes its derived
// facts, all learning off is the memory screen's switch and removes nothing.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/memory/memory_chat_control.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/domain/memory/memory_command.dart';
import 'package:lifeos/features/settings/memory_control_port.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Service extends MemoryFactsService {
  final facts = <MemoryFact>[
    const MemoryFact(id: 'a', content: 'Kahve sevmiyor', addedAt: 't'),
    const MemoryFact(id: 'x', content: 'eski', addedAt: 't', deleted: true),
  ];
  final calls = <String>[];

  @override
  List<MemoryFact> all() => List.of(facts);

  @override
  Future<bool> delete(String id, {String? onlyScope}) async {
    calls.add('delete $id');
    return true;
  }

  @override
  Future<bool> edit(String id, String newContent, {String? onlyScope}) async {
    calls.add('edit $id $newContent');
    return true;
  }

  @override
  Future<MemoryFact> add({
    required String content,
    String? category,
    double confidence = 1.0,
    String? onlyScope,
  }) async {
    calls.add('add $content');
    return MemoryFact(id: 'n', content: content, addedAt: 't');
  }

  @override
  Future<int> removeDerivedWithSensitive(String sensitive) async {
    calls.add('remove $sensitive');
    return 0;
  }
}

void main() {
  late _Service svc;
  late MemoryChatControl c;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    svc = _Service();
    c = MemoryChatControl(MemoryFactsControlPort(svc));
  });

  test(
    'show leaves out forgotten facts; forget is the screen\'s delete',
    () async {
      final shown = await c.handle(const ShowMemory());
      expect(shown.facts.map((f) => f.id), ['a']);
      await c.handle(const ForgetMemory('kahve'), confirmedId: 'a');
      await c.handle(const CorrectMemory('kahve', 'çay'), confirmedId: 'a');
      expect(svc.calls, ['delete a', 'edit a çay sevmiyor']);
    },
  );

  test('a category off is kept and its derived facts go at once', () async {
    final r = await c.handle(const SwitchMemory(on: false, category: 'health'));
    expect(r.kind, MemoryReplyKind.done);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(MemoryCategoryPreferences.key('health')), isFalse);
    expect(svc.calls, ['remove health']);
    await c.handle(const SwitchMemory(on: true, category: 'health'));
    expect(prefs.getBool(MemoryCategoryPreferences.key('health')), isTrue);
    expect(svc.calls, ['remove health'], reason: 'on removes nothing');
  });

  test('all learning off is the screen switch and removes nothing', () async {
    final prefs = await SharedPreferences.getInstance();
    expect(MemoryLearningPreference.isOn(prefs), isTrue);
    final r = await c.handle(const SwitchMemory(on: false));
    expect(r.kind, MemoryReplyKind.done);
    expect(MemoryLearningPreference.isOn(prefs), isFalse);
    expect(svc.calls, isEmpty, reason: 'stored facts stay');
    await c.handle(const SwitchMemory(on: true));
    expect(MemoryLearningPreference.isOn(prefs), isTrue);
  });

  test('an unknown category is refused', () async {
    final r = await c.handle(const SwitchMemory(on: true, category: 'music'));
    expect(r.kind, MemoryReplyKind.failed);
  });
}
