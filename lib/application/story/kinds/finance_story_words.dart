/// Package 8 (L2-070 to L2-073, L2-079) — what the finance kinds of the story
/// slice share: money read from the words with its exact span, minor units,
/// the field and model-row helpers, and one gated write with its status.
///
/// Honesty rules (requests/L2-062.md sections 0 and 12 point 13): a number is
/// money only when a currency mark stands next to it, or when it is the only
/// plain number of the words and the profile currency is known (named
/// conversion). An unclear separator, an unknown or second currency, or more
/// decimals than the currency has leave the amount ASKED; nothing is guessed.
library;

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show
        captureAmountSeparatorAmbiguous,
        captureBareDollarSign,
        captureExplicitCurrencyCode;
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Currencies without minor digits.
const _zeroDigit = {'JPY', 'KRW', 'IDR', 'CLP', 'VND', 'HUF', 'ISK'};

/// Languages that write "1.234,56".
const _commaDecimal = {
  'tr', 'de', 'es', 'fr', 'it', 'pt', 'id', 'nl', 'pl', 'ru', 'ro', 'cs', //
};

int minorDigitsOf(String currency) =>
    _zeroDigit.contains(currency.toUpperCase()) ? 0 : 2;

/// [amount] in minor units of [currency]; null when it has more decimals than
/// the currency keeps (asked, never rounded away) or is not a positive number.
int? minorOf(double amount, String currency) {
  if (!amount.isFinite || amount <= 0) return null;
  final digits = minorDigitsOf(currency);
  var scale = 1;
  for (var i = 0; i < digits; i++) {
    scale *= 10;
  }
  final minor = (amount * scale).round();
  if ((minor / scale - amount).abs() > 1e-9) return null;
  return minor;
}

/// A written number read in [language]; null when the separator is unclear
/// ("10.99" in a Turkish sentence, "1,5,0").
double? readWrittenNumber(String token, String language) {
  final comma = _commaDecimal.contains(language);
  final dec = comma ? ',' : '.';
  final grp = comma ? '.' : ',';
  final parts = token.split(RegExp('[.,]'));
  final seps = [for (final m in RegExp('[.,]').allMatches(token)) m.group(0)!];
  if (parts.any((p) => p.isEmpty)) return null;
  if (seps.isEmpty) return double.tryParse(token);
  bool grouped(List<String> ps) =>
      ps.first.length <= 3 && ps.skip(1).every((p) => p.length == 3);
  if (seps.last == dec && seps.take(seps.length - 1).every((s) => s == grp)) {
    final whole = parts.sublist(0, parts.length - 1);
    if (whole.length > 1 && !grouped(whole)) return null;
    return double.tryParse('${whole.join()}.${parts.last}');
  }
  if (seps.every((s) => s == grp) && grouped(parts)) {
    return double.tryParse(parts.join());
  }
  return null;
}

/// One amount found in the words.
class MoneyWords {
  const MoneyWords({
    required this.span,
    required this.amount,
    required this.currency,
    required this.marked,
    this.decimals = 0,
  });

  /// Decimals as written; more than the currency keeps is asked.
  final int decimals;

  /// The number and its currency mark, in [StoryInput.text].
  final SourceSpan span;

  /// Null: the number cannot be read without a guess.
  final double? amount;

  /// ISO code; null: unclear, unsupported, or no mark and no profile.
  final String? currency;

  /// The currency is written next to the number.
  final bool marked;

  /// Minor units and currency, or null (asked).
  Money? get money {
    final a = amount, c = currency;
    if (a == null || c == null || decimals > minorDigitsOf(c)) return null;
    final m = minorOf(a, c);
    return m == null ? null : Money(m, c);
  }

  SourceConversion get conversion =>
      marked ? SourceConversion.asWritten : SourceConversion.profileCurrency;
}

const _l = r'a-zA-ZçğıöşüÇĞİÖŞÜáéíóúñàèìòùâêîôûäëïöüß';
final _number = RegExp(r'(?<![\d.,])\d+(?:[.,]\d+)*(?![\d])');
final _markAfter = RegExp(
  '^\\s*(?:tl|try|lira[$_l]*|usd|dollars?|dolar[$_l]*|bucks|eur|euros?|'
  'avro[$_l]*|gbp|pounds?|sterlin[$_l]*|quid|jpy|yen|chf|cad|aud|'
  'rub|ars|clp|twd|uyu|zł|pln|pesos?|türk lirası)(?![$_l])|'
  // A sign glued to the next number is that number's ("week 2 US\$400").
  '^\\s*(?:(?:us|ca|au|nz|hk|sg|mx|r|c|a|s)?\\\$|[₺€£¥₹₩])(?!\\d)',
  caseSensitive: false,
);
final _markBefore = RegExp(
  '(?:(?<![$_l])(?:tl|try|usd|eur|gbp|chf|us|ca|au|nz|hk|sg|mx|r|c|a|s)?'
  '[\$€£₺¥₹₩]|(?<![$_l])(?:usd|eur|gbp|try|tl|chf))\\s*\$',
  caseSensitive: false,
);
final _yearLike = RegExp(r'^(?:19|20)\d{2}$');

/// Words that may follow a plain amount without naming a currency. A word of
/// time or frequency ("2 ay önce", "2 a month", "2 por semana") makes the
/// number a count, never money: those are not here.
final _frame = RegExp(
  '^\\s*(?:\$|[.,;!?)]|(?:bütçe|budget|hedef|goal|için|for|'
  'limit|olsun|tutar|toplam|total|presupuesto|budgetiert)(?![$_l]))',
  caseSensitive: false,
);

/// Words before a plain number that make it a day of the month.
final _dayBefore = RegExp(
  '(?:^|[^$_l])(?:ayın|günü|the|am|el|día|tag|den)\\s*\$',
  caseSensitive: false,
);

/// An ordinal dot: "5. günü" ("am 3. Mai" is a day by its "am").
/// Lower case only: "400. I spent" ends a sentence.
final _ordinalAfter = RegExp(r'^\.\s*\p{Ll}', unicode: true);

/// Decimals written after the decimal mark of [language].
int _decimals(String token, String language) {
  final dec = _commaDecimal.contains(language) ? ',' : '.';
  final i = token.lastIndexOf(dec);
  if (i < 0) return 0;
  final tail = token.substring(i + 1);
  return tail.contains(RegExp('[.,]')) ? 0 : tail.length;
}

/// Amounts in [text] (a part's words) whose first character stands at
/// [offset] in the story. A number glued to letters ("15inde", "3rd") or a
/// year without a mark is no amount. A plain number counts only when it is
/// the only one and [profileCurrency] is known, and the words after it are a
/// frame of money (or [frame], given by a kind, e.g. a budget's period).
List<MoneyWords> findMoney(
  String text, {
  required int offset,
  required String language,
  String? profileCurrency,
  bool currencyChosen = true,
  RegExp? frame,
}) {
  final marked = <MoneyWords>[];
  final plain = <(int, int, String)>[];
  for (final m in _number.allMatches(text)) {
    final after = text.substring(m.end);
    final before = text.substring(0, m.start);
    // Glued to letters ("15inde", "5'inde", "A101"): no amount.
    if (RegExp("^['’]?[$_l]").hasMatch(after) && !_markAfter.hasMatch(after) ||
        RegExp('[$_l\\d]\$').hasMatch(before) &&
            !_markBefore.hasMatch(before)) {
      continue;
    }
    final a = _markAfter.firstMatch(after);
    final b = _markBefore.firstMatch(text.substring(0, m.start));
    if (a == null && b == null) {
      // A day of the month ("ayın 5", "on the 3") or an ordinal ("5. gün")
      // is no amount and no count of amounts.
      if (_dayBefore.hasMatch(before) || _ordinalAfter.hasMatch(after)) {
        continue;
      }
      plain.add((m.start, m.end, m.group(0)!));
      continue;
    }
    final start = a != null ? m.start : b!.start;
    final end = a != null ? m.end + a.end : m.end;
    final words = text.substring(start, end);
    final unclear = captureAmountSeparatorAmbiguous(words);
    marked.add(
      MoneyWords(
        span: SourceSpan(offset + start, offset + end),
        amount: unclear ? null : readWrittenNumber(m.group(0)!, language),
        // A bare "\$" while the person chose no currency: the amount stays,
        // its currency is asked.
        currency: !currencyChosen && captureBareDollarSign(words)
            ? currencyAsked
            : captureExplicitCurrencyCode(
                words,
                profileCurrency: profileCurrency,
              ),
        marked: true,
        decimals: _decimals(m.group(0)!, language),
      ),
    );
  }
  if (marked.isNotEmpty) return marked;
  if (plain.length != 1) {
    return [
      for (final (s, e, _) in plain)
        MoneyWords(
          span: SourceSpan(offset + s, offset + e),
          amount: null,
          currency: null,
          marked: false,
        ),
    ];
  }
  final (s, e, token) = plain.single;
  // A year is no amount; a plain number before an unknown word (perhaps a
  // currency the reader does not know) is asked.
  if (_yearLike.hasMatch(token)) return const [];
  final rest = text.substring(e);
  final usable =
      _frame.hasMatch(rest) || (frame != null && frame.hasMatch(rest));
  return [
    MoneyWords(
      span: SourceSpan(offset + s, offset + e),
      amount: usable ? readWrittenNumber(token, language) : null,
      currency: usable ? profileCurrency?.toUpperCase() : null,
      marked: false,
      decimals: _decimals(token, language),
    ),
  ];
}

/// The money field of a proposal: the value with its span when the words
/// give amount and currency, else asked. A plain number with the profile
/// currency carries that named conversion.
SourcedField moneyField(String key, MoneyWords? w) {
  final money = w?.money;
  return SourcedField(
    key: key,
    spec: const MoneySpec(),
    value: money,
    span: money == null ? null : w!.span,
    conversion: money == null ? SourceConversion.asWritten : w!.conversion,
    checkFields: const {SourceField.amount, SourceField.currency},
  );
}

/// A text field taken from the words at [span] of [input]; null span = asked.
SourcedField wordsField(
  String key,
  StoryInput input,
  SourceSpan? span, {
  FieldSpec spec = const TextSpec(),
}) => SourcedField(
  key: key,
  spec: spec,
  value: span?.of(input.text).trim(),
  span: span,
  checkFields: span == null ? const {} : const {SourceField.type},
);

/// The model-check values of a money field: amount as written, currency.
({List<ModelValue> values, String? currency}) moneyCheck(SourcedField? f) {
  final m = f?.value;
  if (m is! Money) return (values: const [], currency: null);
  var scale = 1;
  for (var i = 0; i < minorDigitsOf(m.currency); i++) {
    scale *= 10;
  }
  return (
    values: [ModelValue(f!.key, m.minor / scale, ValueUnit.money)],
    currency: f.conversion == SourceConversion.profileCurrency
        ? null
        : m.currency,
  );
}

/// The words of [p]'s text fields as model-row names (each must be written).
Map<String, String> namesOf(Proposal p, Iterable<String> keys) => {
  for (final k in keys)
    if (p.field(k)?.value case final String v when v.isNotEmpty) k: v,
};

/// A copy of [fields] with [key] set by the person (fix): no span, conversion
/// `confirmed`.
List<SourcedField> fixedFields(
  List<SourcedField> fields,
  String key,
  Object? value,
) => [
  for (final f in fields)
    if (f.key == key)
      SourcedField(
        key: f.key,
        spec: f.spec,
        value: value,
        conversion: SourceConversion.confirmed,
        checkFields: f.checkFields,
      )
    else
      f,
];

/// Problems every finance proposal shares: an asked field, a value without a
/// source (a defect of the kind, never shown as saved).
List<FieldProblem> askedProblems(Proposal p, Iterable<String> required) => [
  for (final k in required)
    if (p.field(k) == null || p.field(k)!.asked) FieldProblem(k, 'asked'),
  for (final f in p.fields)
    if (!f.hasSource) FieldProblem(f.key, 'no_source'),
];

/// The owner of the active scope, the way the finance family stamps it.
String activeFinanceOwner() =>
    FinanceOwnerRefs.forScope(ScopeService.currentScope());

/// ONE gated write of [kind] with the key and record id of [c]. Another
/// active owner than [c.ownerRef] writes nothing ([StoryWriteStatus.foreignOwner]).
Future<KindWriteResult> gatedStoryWrite(
  KindWriteContext c, {
  required String kind,
  required Future<void> Function() apply,
  String Function() activeOwner = activeFinanceOwner,
}) async {
  final WriteResult r;
  try {
    if (activeOwner() != c.ownerRef) {
      return KindWriteResult(
        StoryWriteStatus.foreignOwner,
        recordId: c.recordId,
      );
    }
    r = await c.gate.run(
      TxWrite(
        kind: kind,
        op: c.op,
        recordId: c.recordId,
        ownerRef: c.ownerRef,
        source: c.source,
        origin: c.origin,
        occurredAt: c.occurredAt.toUtc().millisecondsSinceEpoch,
        idempotencyKey: c.key,
      ),
      apply,
    );
  } on Object catch (e) {
    return KindWriteResult(
      StoryWriteStatus.failed,
      recordId: c.recordId,
      error: e.runtimeType.toString(),
    );
  }
  final status = switch (r.status) {
    WriteStatus.applied when r.duplicate => StoryWriteStatus.duplicate,
    WriteStatus.applied => StoryWriteStatus.applied,
    WriteStatus.rejected => StoryWriteStatus.rejected,
    WriteStatus.rolledBack || WriteStatus.failed => StoryWriteStatus.failed,
  };
  return KindWriteResult(
    status,
    journalId: r.journalId,
    recordId: c.recordId,
    error: r.error,
  );
}

/// L2-080 — what a finance store offers the history beside its port: the
/// change and the deletion of ONE standing row, found by its id. A port
/// without it takes no correction and no deletion.
abstract interface class StoryRowEditor<R> {
  /// Every value of [row] over the owner's standing row [recordId], its name
  /// too; the currency of the row never changes. Throws when there is none.
  Future<void> amend(String ownerRef, String recordId, R row);

  /// Marks the owner's standing row [recordId] deleted.
  Future<void> remove(String ownerRef, String recordId);
}

/// Another standing record already has the corrected name.
class StoryNameTaken implements Exception {
  const StoryNameTaken();
}

/// Another of [rows] than [id] has [key]. A record that has it already keeps
/// it: a change of another value is not refused for an old double name.
bool nameTakenBy<R>(
  Iterable<R> rows,
  String id, {
  required String Function(R row) idOf,
  required Object Function(R row) keyOf,
  required Object key,
}) =>
    rows.any((r) => idOf(r) != id && keyOf(r) == key) &&
    !rows.any((r) => idOf(r) == id && keyOf(r) == key);

/// [renameMeets] over [rows]: whether the record [id] may not be called
/// [name] beside the others, as [key] reads names.
bool renameTakenBy<R>(
  Iterable<R> rows,
  String id, {
  required String Function(R row) idOf,
  required String Function(R row) nameOf,
  required String name,
  required String Function(String) key,
}) => renameMeets(
  name,
  rows.where((r) => idOf(r) == id).map(nameOf).firstOrNull ?? '',
  [
    for (final r in rows)
      if (idOf(r) != id) nameOf(r),
  ],
  key,
);

/// A correction ([row]) or a deletion of the record [c] names, as ONE gated
/// write. [taken]: another standing record of the owner has the new name
/// (asked before the write and again inside its transaction).
Future<KindWriteResult> storyRowChange<R>(
  KindWriteContext c, {
  required String kind,
  required StoryRowEditor<R>? editor,
  R? row,
  Future<bool> Function()? taken,
  String Function() activeOwner = activeFinanceOwner,
}) async {
  KindWriteResult refused(String why) => KindWriteResult(
    StoryWriteStatus.rejected,
    recordId: c.recordId,
    error: why,
  );
  if (activeOwner() != c.ownerRef) {
    return KindWriteResult(StoryWriteStatus.foreignOwner, recordId: c.recordId);
  }
  final delete = c.op == WriteOp.delete;
  if (editor == null || (!delete && (c.op != WriteOp.update || row == null))) {
    return refused('op');
  }
  if (c.replaces == null || c.replaces != c.recordId) {
    return refused('replaces');
  }
  try {
    if (!delete && taken != null && await taken()) return refused('exists');
  } on Object catch (e) {
    return KindWriteResult(
      StoryWriteStatus.failed,
      recordId: c.recordId,
      error: e.runtimeType.toString(),
    );
  }
  return gatedStoryWrite(
    c,
    kind: kind,
    activeOwner: activeOwner,
    apply: () async {
      if (delete) return editor.remove(c.ownerRef, c.recordId);
      if (taken != null && await taken()) throw const StoryNameTaken();
      await editor.amend(c.ownerRef, c.recordId, row as R);
    },
  );
}
