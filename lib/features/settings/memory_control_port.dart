/// L2-096 — the chat's memory control over the stores the memory screen
/// uses: the facts of the signed-in scope ([MemoryFactsService]) and the
/// switches of the sensitive categories ([MemoryCategoryPreferences]). A
/// forget is the screen's delete (a mark that keeps a derived fact from
/// coming back); switching a category off removes its derived facts at once,
/// as the screen does.
library;

import 'package:lifeos/application/memory/memory_chat_control.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MemoryFactsControlPort implements MemoryControlPort {
  MemoryFactsControlPort(
    this._facts, {
    Future<SharedPreferences> Function()? prefs,
    this.onChanged,
  }) : _prefs = prefs ?? SharedPreferences.getInstance;

  final MemoryFactsService _facts;
  final Future<SharedPreferences> Function() _prefs;

  /// Called after every write, so the memory screen shows the change.
  final Future<void> Function()? onChanged;

  Future<T> _changed<T>(T result) async {
    await _notify();
    return result;
  }

  /// A refresh that fails does not turn a written change into a failure.
  Future<void> _notify() async {
    try {
      await onChanged?.call();
    } on Object {
      // the screen reads the store again when it opens
    }
  }

  /// An offer nobody kept yet (L2-099) is not memory: never shown, forgotten
  /// or corrected from the chat.
  @override
  Future<List<MemoryFact>> active() async => [
    for (final f in _facts.all())
      if (!f.deleted && !f.pending) f,
  ];

  @override
  Future<bool> forget(String id, {String? owner}) async =>
      _changed(await _facts.delete(id, onlyScope: owner));

  @override
  Future<bool> edit(String id, String content, {String? owner}) async =>
      _changed(await _facts.edit(id, content, onlyScope: owner));

  @override
  Future<MemoryFact> addOwn(
    String content, {
    String? category,
    String? owner,
  }) async => _changed(
    await _facts.add(content: content, category: category, onlyScope: owner),
  );

  @override
  Future<void> setCategory(String category, bool on) async {
    await MemoryCategoryPreferences.write(await _prefs(), category, on);
    if (!on) await _facts.removeDerivedWithSensitive(category);
    await _notify();
  }

  /// All learning off: memory derives nothing new and leaves what it
  /// derived before as it is (see [MemoryLearningPreference]).
  @override
  Future<void> setLearning(bool on) async {
    await MemoryLearningPreference.write(await _prefs(), on);
    await _notify();
  }
}
