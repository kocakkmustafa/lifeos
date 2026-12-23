// L2-061: every way a model answer reaches a store is listed here, read from
// the code. A new way (a new gateway call, a new reader of a model answer)
// turns this red until it is listed WITH its source check.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/ai_gateway.dart';

/// Gateway task -> (file that calls it, where its answer goes, the marker of
/// the check in the file that writes it).
const _paths = <String, ({String caller, String writer, String check})>{
  'journal_extract': (
    caller: 'lib/features/today/domain/ai_parse_service.dart',
    // The only bridge from a journal answer to the database.
    writer: 'lib/features/today/domain/ai_entry_apply_service.dart',
    check: 'source.check(result)',
  ),
  'metrics_extract': (
    caller: 'lib/features/brain/brain_service.dart',
    writer: 'lib/features/brain/domain/z_report_pipeline.dart',
    check: 'checkModelRows(transcript',
  ),
  'ask': (
    caller: 'lib/features/brain/brain_service.dart',
    // An answer text that is shown, never a record (BrainAnswer).
    writer: 'lib/features/brain/brain_service.dart',
    check: 'BrainAnswer(text: text, usedCells: const [], grounded: false)',
  ),
};

/// Tasks no code calls; calling one needs a row in [_paths].
const _unused = {'narrative_extract'};

/// Readers of a model answer -> the gateway task they read.
const _readers = {
  'AiParseResult.fromJson(': 'journal_extract',
  'parseExtractedMetrics(': 'metrics_extract',
};

List<File> _dart() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart') && !f.path.contains('/l10n/'))
    .toList();

String _rel(File f) => f.path.replaceAll(r'\', '/');

void main() {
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
    final call = RegExp(r'\.execute\(\s*\w+,\s*AiTextTask\.(\w+)');
    final found = <String, Set<String>>{};
    for (final f in _dart()) {
      for (final m in call.allMatches(f.readAsStringSync())) {
        final task = AiTextTask.values.byName(m.group(1)!).wire;
        (found[task] ??= {}).add(_rel(f));
      }
    }
    for (final MapEntry(:key, :value) in found.entries) {
      expect(_unused.contains(key), isFalse, reason: '$key is called now');
      expect(_paths[key], isNotNull, reason: '$key: not listed');
      expect(value, {_paths[key]!.caller}, reason: key);
    }
    expect(found.keys.toSet(), _paths.keys.toSet());
  });

  test('every reader of a model answer is listed', () {
    for (final f in _dart()) {
      final s = f.readAsStringSync();
      for (final MapEntry(:key, :value) in _readers.entries) {
        if (!s.contains(key)) continue;
        final allowed = {
          _paths[value]!.caller,
          // Where the reader itself is defined.
          'lib/features/today/domain/models/ai_entry_models.dart',
          'lib/features/brain/brain_service.dart',
        };
        expect(allowed, contains(_rel(f)), reason: '$key in ${_rel(f)}');
      }
    }
  });

  test('each writer runs its check', () {
    for (final MapEntry(:key, :value) in _paths.entries) {
      expect(
        File(value.writer).readAsStringSync(),
        contains(value.check),
        reason: key,
      );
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
