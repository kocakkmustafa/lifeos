import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';

/// [SearchMemorySource] over the store the memory keeps its facts in
/// (`ai_memory_facts`, through [MemoryFactsService]). It only reads: it
/// writes no fact, keeps no copy and changes no `lastUsedAt`.
///
/// It gives the facts of [owner] only while [owner] is the signed-in
/// account: the store shows only the active account's facts, and the check
/// and the read happen without an await in between, so an account switch
/// cannot fall between them.
class MemoryFactsSearchSource implements SearchMemorySource {
  /// [facts] gives a new reader for every read: a reader made before an
  /// erasure reads nothing after it.
  MemoryFactsSearchSource(this._facts, {String Function()? scope})
    : _scope = scope ?? ScopeService.currentScope;

  final MemoryFactsService Function() _facts;
  final String Function() _scope;

  @override
  List<MemoryFact> factsOf(String owner) {
    if (owner.isEmpty) return const [];
    if (RecordErasureHook.ownerRefOfScope(_scope()) != owner) return const [];
    // Null: the store is not open; nothing, never an error.
    return _facts().snapshotIfAvailable() ?? const [];
  }
}
