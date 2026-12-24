// L2-061: every way a model answer reaches a store is listed here, read from
// the code. A new way (a new gateway call, a new reader of a model answer)
// turns this red until it is listed WITH its source check.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/ai_gateway.dart';

/// Gateway task -> each way it is called: (file that calls it, where its
/// answer goes, the marker of the check in the file that writes it).
const _paths = <String, List<({String caller, String writer, String check})>>{
  'journal_extract': [
    (
      caller: 'lib/features/today/domain/ai_parse_service.dart',
      // The only bridge from a journal answer to the database.
      writer: 'lib/features/today/domain/ai_entry_apply_service.dart',
      check: 'source.check(result)',
    ),
  ],
  'metrics_extract': [
    (
      caller: 'lib/features/brain/brain_service.dart',
      writer: 'lib/features/brain/domain/z_report_pipeline.dart',
      check: 'checkModelRows(transcript',
    ),
  ],
  'ask': [
    (
      caller: 'lib/features/brain/brain_service.dart',
      // An answer text that is shown, never a record (BrainAnswer).
      writer: 'lib/features/brain/brain_service.dart',
      check: 'BrainAnswer(text: text, usedCells: const [], grounded: false)',
    ),
    (
      // L2-101: the period summary's picks; the answer is read only as ids
      // of the menu and every picked number is proved again from the
      // records. Never a record, never shown as text.
      caller: 'lib/app/di/period_narrator_binding.dart',
      writer: 'lib/core/search/period_answer.dart',
      check: 'if (decoded is! Map || decoded.length != 1) return null;',
    ),
  ],
};

/// Tasks no code calls; calling one needs a row in [_paths].
const _unused = {'narrative_extract'};

/// Readers of a model answer -> the gateway task they read.
const _readers = {
  'AiParseResult.fromJson(': 'journal_extract',
  'AiAction.fromJson(': 'journal_extract',
  'parseExtractedMetrics(': 'metrics_extract',
  'ExtractedMetric(': 'metrics_extract',
  'ExtractedMetric.absent(': 'metrics_extract',
};

const _gateway = 'lib/core/services/ai_gateway.dart';

/// Screens that only ask the person to share a text for a task (the answer
/// goes to the listed caller, never to a store from here).
const _consentAsks = {
  'journal_extract': {
    'lib/features/chat/chat_page.dart',
    'lib/features/today/presentation/screens/ai_journal_entry_screen.dart',
  },
  'metrics_extract': {'lib/features/brain/presentation/z_report_screen.dart'},
  'ask': {'lib/features/brain/presentation/period_ai_summary.dart'},
};

List<File> _dart() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart') && !f.path.contains('/l10n/'))
    .toList();

String _rel(File f) => f.path.replaceAll(r'\', '/');

/// `.execute` not called on the spot ("final f = remote.execute;"): a
/// gateway call through a variable would slip past the call scan.
final _tearOff = RegExp(r'\.execute\b(?!\s*(?:<[^;()]*>)?\s*\()');

void main() {
  test('a torn-off execute is seen, a call is not', () {
    expect(_tearOff.hasMatch('final f = remote.execute;'), isTrue);
    expect(_tearOff.hasMatch('run(remote.execute, task)'), isTrue);
    expect(_tearOff.hasMatch("db.execute('x')"), isFalse);
    expect(_tearOff.hasMatch('remote.execute<Foo>(task)'), isFalse);
    expect(_tearOff.hasMatch('final f = remote.execute<Foo>;'), isTrue);
    expect(_tearOff.hasMatch('remote.execute (\n task)'), isFalse);
  });

  test('no gateway execute is torn off outside the gateway', () {
    for (final f in _dart()) {
      if (_rel(f) == _gateway) continue;
      expect(
        _tearOff.hasMatch(f.readAsStringSync()),
        isFalse,
        reason: 'execute held in a variable in ${_rel(f)}',
      );
    }
  });

  test('every gateway task is listed or unused', () {
    for (final t in AiTextTask.values) {
      expect(
        _paths.containsKey(t.wire) || _unused.contains(t.wire),
        isTrue,
        reason: '${t.wire}: list its way to a store and its check',
      );
    }
  });

  test('every gateway call is a listed way, in its listed file', () {
    // Any `.execute(` whose first argument is not a text literal (a database
    // statement) is a gateway call: it must name its task literally, so a
    // task held in a variable cannot slip past this list.
    final call = RegExp(r'\.execute\(\s*');
    final task = RegExp(r'^[^;]*?AiTextTask\.(\w+)');
    final found = <String, Set<String>>{};
    for (final f in _dart()) {
      if (_rel(f) == _gateway) continue;
      final s = f.readAsStringSync();
      for (final m in call.allMatches(s)) {
        final rest = s.substring(m.end);
        if (rest.startsWith("'") || rest.startsWith('"')) continue;
        final t = task.firstMatch(rest);
        expect(
          t,
          isNotNull,
          reason: 'a gateway call without a literal task in ${_rel(f)}',
        );
        final wire = AiTextTask.values.byName(t!.group(1)!).wire;
        (found[wire] ??= {}).add(_rel(f));
      }
    }
    for (final MapEntry(:key, :value) in found.entries) {
      expect(_unused.contains(key), isFalse, reason: '$key is called now');
      expect(_paths[key], isNotNull, reason: '$key: not listed');
      expect(value, {for (final w in _paths[key]!) w.caller}, reason: key);
    }
    expect(found.keys.toSet(), _paths.keys.toSet());
  });

  test('every use of a gateway task is a listed caller or a consent ask', () {
    final use = RegExp(r'AiTextTask\.(\w+)');
    final names = {for (final t in AiTextTask.values) t.name};
    for (final f in _dart()) {
      if (_rel(f) == _gateway) continue;
      for (final m in use.allMatches(f.readAsStringSync())) {
        if (!names.contains(m.group(1))) continue; // `AiTextTask.wire` in docs
        final wire = AiTextTask.values.byName(m.group(1)!).wire;
        final allowed = {
          for (final w in _paths[wire] ?? const []) w.caller,
          ...?_consentAsks[wire],
        };
        expect(allowed, contains(_rel(f)), reason: '$wire in ${_rel(f)}');
      }
    }
  });

  test('every reader of a model answer is listed', () {
    for (final f in _dart()) {
      final s = f.readAsStringSync();
      for (final MapEntry(:key, :value) in _readers.entries) {
        if (!s.contains(key)) continue;
        final allowed = {
          for (final w in _paths[value]!) w.caller,
          // Where the reader itself is defined.
          'lib/features/today/domain/models/ai_entry_models.dart',
          'lib/features/brain/brain_service.dart',
          'lib/features/brain/domain/z_report_pipeline.dart',
        };
        expect(allowed, contains(_rel(f)), reason: '$key in ${_rel(f)}');
      }
    }
  });

  test('each writer runs its check', () {
    for (final MapEntry(:key, :value) in _paths.entries) {
      for (final way in value) {
        expect(
          File(way.writer).readAsStringSync(),
          contains(way.check),
          reason: '$key in ${way.writer}',
        );
      }
    }
  });

  test('the journal bridge needs the source and skips what has none', () {
    final s = File(
      'lib/features/today/domain/ai_entry_apply_service.dart',
    ).readAsStringSync();
    expect(s, contains('required AiAnswerSource source'));
    expect(s, contains('if (!verdict.canSave(i)) continue;'));
    // Every caller of the bridge passes the text the model read.
    for (final f in _dart()) {
      final t = f.readAsStringSync();
      if (!t.contains('aiEntryApplyServiceProvider') ||
          !RegExp(r'\.apply\(').hasMatch(t)) {
        continue;
      }
      expect(t, contains('source:'), reason: _rel(f));
    }
  });
}
