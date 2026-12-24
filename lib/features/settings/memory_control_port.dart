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
  }) : _prefs = prefs ?? SharedPreferences.getInstance;

  final MemoryFactsService _facts;
  final Future<SharedPreferences> Function() _prefs;

  @override
  Future<List<MemoryFact>> active() async => [
    for (final f in _facts.all())
      if (!f.deleted) f,
  ];

  @override
  Future<bool> forget(String id) => _facts.delete(id);

  @override
  Future<bool> edit(String id, String content) => _facts.edit(id, content);

  @override
  Future<MemoryFact> addOwn(String content, {String? category}) =>
      _facts.add(content: content, category: category);

  @override
  Future<void> setCategory(String category, bool on) async {
    if (!MemoryCategoryPreferences.categories.contains(category)) {
      throw ArgumentError.value(category, 'category');
    }
    final prefs = await _prefs();
    if (!await prefs.setBool(MemoryCategoryPreferences.key(category), on)) {
      throw StateError('Memory category preference was not saved');
    }
    if (!on) await _facts.removeDerivedWithSensitive(category);
  }

  /// There is no switch for all learning yet: the answer says it was not
  /// done, nothing changes.
  @override
  Future<void> setLearning(bool on) async =>
      throw UnsupportedError('memory learning switch');
}
