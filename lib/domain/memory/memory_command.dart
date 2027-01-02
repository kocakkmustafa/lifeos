/// L2-096 — what the person asks the chat to do with what the app learned
/// about them: show it, correct it, forget it, stop or start learning a
/// sensitive category or everything. Rule based, Turkish and English; no
/// network, no model. A sentence that is not clearly one of these gives null
/// (it then goes on as an ordinary chat message), and nothing is guessed:
/// the target of a forget or a correction is the person's own words.
library;

import 'package:lifeos/domain/memory/memory_question_parser.dart';

/// L2-096 — the memory commands of the chat (show, forget, correct, stop
/// learning) handed over before a sent sentence is routed. While false the
/// chat is exactly the old one. Listed in tool/policy/build_settings.json.
const bool kMemoryChatCommands = true;

sealed class MemoryCommand {
  const MemoryCommand();
}

/// "Ne biliyorsun benim hakkımda?", "what do you remember about me?"
final class ShowMemory extends MemoryCommand {
  const ShowMemory();
}

/// "Şunu unut: kahve sevmiyorum", "forget that I live in Ankara".
final class ForgetMemory extends MemoryCommand {
  const ForgetMemory(this.target);

  /// The person's words naming the fact (never empty).
  final String target;
}

/// "Düzelt: Ankara yerine İzmir", "correct: Ankara -> Izmir".
final class CorrectMemory extends MemoryCommand {
  const CorrectMemory(this.target, this.replacement);
  final String target;
  final String replacement;
}

/// "Sağlığımı hatırlama", "stop remembering my finances", "hafızayı kapat".
/// [category] null = all learning.
final class SwitchMemory extends MemoryCommand {
  const SwitchMemory({required this.on, this.category});
  final bool on;

  /// 'health', 'finance', 'relationships'; null = everything.
  final String? category;
}

abstract final class MemoryCommandParser {
  static const int maxLength = 300;

  static MemoryCommand? parse(String text) {
    final raw = text.trim();
    if (raw.isEmpty || raw.length > maxLength) return null;
    // A question never changes memory; only "what do you know" is asked.
    if (raw.endsWith('?')) return _show(raw);
    return _correct(raw) ?? _forget(raw) ?? _switch(raw) ?? _show(raw);
  }

  // ---- show -------------------------------------------------------------

  static final _showRe = RegExp(
    r'^(benim hakkimda )?(ne|neler) (biliyorsun|hatirliyorsun|ogrendin)'
    r'( benim hakkimda)?$'
    r'|^hafiza(m)?(da|nda)? (ne|neler) var$'
    r'|^hafizami goster$'
    r'|^what do you (know|remember) about me$'
    r'|^what have you learned about me$'
    r'|^show (me )?(my )?memory$',
  );

  static MemoryCommand? _show(String raw) =>
      _showRe.hasMatch(MemoryQuestionParser.normalize(raw))
      ? const ShowMemory()
      : null;

  // ---- forget -----------------------------------------------------------

  /// The target is cut from the raw text (its letters as the person wrote
  /// them), so it can be found among the facts.
  static final _forgetRe = RegExp(
    // Only forms that name memory: a sentence that merely ends in "unut"
    // ("toplantıyı unut") or starts with "forget" ("forget the coffee, I had
    // tea") is no command.
    r'^(?:(?:şunu|sunu|bunu)\s+)?unut\s*[:,-]?\s+(.+)$'
    r'|^(.+?)\s+bilgisini\s+unut$'
    r'|^forget\s*(?:that\s+|:\s*)(.+)$',
    caseSensitive: false,
    unicode: true,
  );

  static MemoryCommand? _forget(String raw) {
    final m = _forgetRe.firstMatch(raw);
    if (m == null) return null;
    final target = _clean(m.group(1) ?? m.group(2) ?? m.group(3) ?? '');
    // "unut gitsin", "forget it": no fact named.
    if (target.isEmpty ||
        _empty.contains(MemoryQuestionParser.normalize(target))) {
      return null;
    }
    return ForgetMemory(target);
  }

  static const _empty = {
    'it',
    'that',
    'this',
    'everything',
    'gitsin',
    'bunu',
    'sunu',
    'onu',
    'hepsini',
    'her seyi',
  };

  // ---- correct ----------------------------------------------------------

  static final _correctRe = RegExp(
    r'^(?:düzelt|duzelt|correct|fix)\s*[:,-]?\s+(.+?)\s*(?:->|→|=>)\s*(.+)$'
    r'|^(?:düzelt|duzelt)\s*[:,-]?\s+(.+?)\s+yerine\s+(.+)$'
    // "Correct, I paid 50 to Ali" answers a question: no comma form here.
    r'|^correct\s*:?\s+(.+?)\s+to\s+(.+)$',
    caseSensitive: false,
    unicode: true,
  );

  static MemoryCommand? _correct(String raw) {
    final m = _correctRe.firstMatch(raw);
    if (m == null) return null;
    final target = _clean(m.group(1) ?? m.group(3) ?? m.group(5) ?? '');
    final repl = _clean(m.group(2) ?? m.group(4) ?? m.group(6) ?? '');
    if (target.isEmpty || repl.isEmpty || target == repl) return null;
    return CorrectMemory(target, repl);
  }

  // ---- switch -----------------------------------------------------------

  static const _categoryWords = {
    'health': ['sagligimi', 'sagligim', 'saglik', 'health', 'my health'],
    'finance': [
      'paramla ilgili',
      'paramla',
      'finansimi',
      'finans',
      'harcamalarimi',
      'money',
      'my money',
      'finances',
      'my finances',
    ],
    'relationships': [
      'iliskilerimi',
      'iliskiler',
      'insanlari',
      'relationships',
      'my relationships',
      'people',
    ],
  };

  static final _offRe = RegExp(
    r'^(.+?) (hatirlama|ogrenme)$'
    r'|^(.+?) (hafizasini kapat|ogrenmeyi kapat)$'
    r'|^stop (remembering|learning) (about )?(.+)$'
    r'|^(do not|dont|don t) (remember|learn) (anything about )?(.+)$',
  );
  static final _onRe = RegExp(
    r'^(.+?) (hatirlayabilirsin|ogrenebilirsin)$'
    r'|^(.+?) (hafizasini ac|ogrenmeyi ac)$'
    r'|^you (can|may) (remember|learn) (about )?(.+)$',
  );
  static final _allOff = RegExp(
    r'^(hafizayi|ogrenmeyi) kapat$|^hicbir sey (hatirlama|ogrenme)$'
    r'|^(turn|switch) off (the )?memory$|^stop (remembering|learning)( anything)?$',
  );
  static final _allOn = RegExp(
    r'^(hafizayi|ogrenmeyi) ac$|^(turn|switch) on (the )?memory$',
  );

  static MemoryCommand? _switch(String raw) {
    final n = MemoryQuestionParser.normalize(raw);
    if (_allOff.hasMatch(n)) return const SwitchMemory(on: false);
    if (_allOn.hasMatch(n)) return const SwitchMemory(on: true);
    final off = _offRe.firstMatch(n);
    if (off != null) {
      final words =
          off.group(1) ?? off.group(3) ?? off.group(7) ?? off.group(11);
      final c = _category(words);
      return c == null ? null : SwitchMemory(on: false, category: c);
    }
    final on = _onRe.firstMatch(n);
    if (on != null) {
      final words = on.group(1) ?? on.group(3) ?? on.group(8);
      final c = _category(words);
      return c == null ? null : SwitchMemory(on: true, category: c);
    }
    return null;
  }

  static String? _category(String? words) {
    if (words == null) return null;
    final w = words.trim();
    for (final e in _categoryWords.entries) {
      if (e.value.contains(w)) return e.key;
    }
    return null;
  }

  static String _clean(String s) => s
      .trim()
      .replaceAll(RegExp(r'''^["'“”‘’«»]+|["'“”‘’«».!?]+$'''), '')
      .trim();
}
