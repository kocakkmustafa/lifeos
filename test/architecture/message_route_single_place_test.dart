// L2-053 — guard: whether a typed part is a question, plan, record, change or
// negation is decided in ONE place, `lib/domain/routing/message_router.dart`.
//
// Red when:
//  * chat (AI off) or Nehir stops asking the router first;
//  * a file in lib/features or lib/domain (outside lib/domain/routing) gets
//    its own question-mark set, its own question-word list or its own
//    negation list, and is not in the frozen inventory below with a reason.
//
// If it is red for a new file: decide through `routeMessage(...)` instead.
// Only a file that does not route (a second guard after the router, a
// splitter, UI text) may be added to [_inventory], with its reason.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Files that today carry a signature below, and why that is not a second
/// router. Frozen 2026-12-23.
const _inventory = <String, String>{
  // Parser's own guard on a part the router already sent as a record
  // (L2-058): a price, someone else's record, a conditional. Second guard,
  // never a route of its own.
  'lib/domain/compute/quick_capture_claim.dart': 'second guard after router',
  // Sentence splitter: punctuation, not a decision.
  'lib/domain/compute/quick_capture_lexicon.dart': 'splitter punctuation',
  // Answers a question the router already routed as a question: which
  // metric and which period, never whether it is a question.
  'lib/domain/memory/memory_question_parser.dart': 'answers routed questions',
  // Medicine and habit wording: "I did not take it" is not a plan to save;
  // works on a part the router already sent on.
  'lib/features/chat/local_health_intent.dart': 'second guard after router',
  'lib/features/chat/local_life_intent.dart': 'second guard after router',
  // UI and template text that happens to contain the words.
  'lib/features/brain/domain/period_digest.dart': 'UI text',
  'lib/features/templates/data/template_l10n.dart': 'template text',
  'lib/features/templates/data/template_l10n_en_finance.dart': 'template text',
};

/// Further places named in the inventory of 2026-12-23 that carry no
/// signature but used to decide; they must keep their role.
const _named = <String, String>{
  // Thin wrapper: Nehir's split now comes from routeMessage.
  'lib/features/nehir/nehir_niyet.dart': 'routeMessage(',
  // Unknown record part with a kind word: asks the amount, routes nothing.
  'lib/features/chat/local_chat_intent.dart': '_ambiguousKind',
  // Change of a named record; the router's change parts go here.
  'lib/features/chat/local_edit_intent.dart': 'parseLocalEdit',
};

final _qmark = RegExp(r'[？؟]');
final _negEn = RegExp(r"n't|didn");
final _negTr = RegExp(r'm[ae]d[ıi]|icmedim|almadim|degil|değil');

String _code(String path) => File(
  path,
).readAsLinesSync().where((l) => !l.trimLeft().startsWith('//')).join('\n');

List<String> _signatures(String code) {
  final lower = code.toLowerCase();
  return [
    if (_qmark.hasMatch(code)) 'question-mark set',
    if (lower.contains('ne kadar') && lower.contains('how much'))
      'question-word list',
    if (_negEn.hasMatch(lower) && _negTr.hasMatch(lower)) 'negation list',
  ];
}

Iterable<String> _dartFiles(String dir) => Directory(dir)
    .listSync(recursive: true)
    .whereType<File>()
    .map((f) => f.path.replaceAll(r'\', '/'))
    .where((p) => p.endsWith('.dart') && !p.endsWith('.g.dart'));

void main() {
  test('chat (AI off) asks the router before any local reader', () {
    const readers = [
      '_handleLocalLife(',
      '_handleLocalLifestyle(',
      '_handleLocalHealth(',
      '_localCapture(',
      '_localRecord(',
    ];
    final page = File('lib/features/chat/chat_page.dart').readAsStringSync();
    final aiOff = page.indexOf('if (!await _aiOn())');
    expect(aiOff, isNonNegative);
    final call = page.indexOf('_routeLocal(', aiOff);
    expect(call, greaterThan(aiOff), reason: 'AI-off branch must route');
    // Nothing reads the whole text between the AI-off check and the router.
    final before = page.substring(aiOff, call);
    for (final reader in readers) {
      expect(before.contains(reader), isFalse, reason: '$reader before route');
    }
    final src = File(
      'lib/features/chat/chat_page_route.dart',
    ).readAsStringSync();
    final start = src.indexOf('Future<void> _routeLocal(');
    final route = src.indexOf('routeMessage(', start);
    expect(route, greaterThan(start), reason: '_routeLocal calls routeMessage');
    for (final reader in readers) {
      final i = src.indexOf(reader, start);
      expect(i < 0 || i > route, isTrue, reason: '$reader before route');
    }
  });

  test('Nehir asks the router', () {
    final sor = File(
      'lib/features/nehir/nehir_anlat_sor.dart',
    ).readAsStringSync();
    expect(sor.contains('nehirAyir('), isTrue);
    final niyet = File(
      'lib/features/nehir/nehir_niyet.dart',
    ).readAsStringSync();
    final start = niyet.indexOf('NehirAyrim nehirAyir(');
    expect(start, isNonNegative);
    expect(niyet.indexOf('routeMessage(', start), greaterThan(start));
  });

  test('no surface keeps its own question, plan or negation list', () {
    final found = <String, List<String>>{};
    for (final dir in ['lib/features', 'lib/domain']) {
      for (final path in _dartFiles(dir)) {
        if (path.startsWith('lib/domain/routing/')) continue;
        final sig = _signatures(_code(path));
        if (sig.isNotEmpty) found[path] = sig;
      }
    }
    final extra = {
      for (final e in found.entries)
        if (!_inventory.containsKey(e.key)) e.key: e.value,
    };
    expect(
      extra,
      isEmpty,
      reason: 'decide through routeMessage (lib/domain/routing); see head',
    );
    final stale = [
      for (final k in _inventory.keys)
        if (!found.containsKey(k)) k,
    ];
    expect(stale, isEmpty, reason: 'inventory entry without signature: remove');
  });

  test('named places keep their role', () {
    for (final MapEntry(key: path, value: mark) in _named.entries) {
      expect(
        File(path).readAsStringSync().contains(mark),
        isTrue,
        reason: path,
      );
    }
  });

  test('the signatures still see a new list (counter example)', () {
    expect(_signatures("final q = RegExp(r'[?？؟]');"), isNotEmpty);
    expect(_signatures("const w = ['ne kadar', 'how much'];"), isNotEmpty);
    expect(_signatures("final n = RegExp(r\"içmedim|didn't\");"), isNotEmpty);
    expect(_signatures('final a = 1;'), isEmpty);
  });
}
