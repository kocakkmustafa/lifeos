// L2-090 r3 — the measure of values: what a proposal says against what a
// careful person takes from the sentence (roadmap 4.3: precision, dangerous
// wrong write, must ask). Pure functions, no file reading: the runner
// (`story_value_accuracy_test.dart`) feeds them and the proof test
// (`story_measure_test.dart`) feeds them made-up cases.
//
// A proposal is RIGHT only when its kind is expected AND every field the
// expected record names is firm and equal; WRONG when it is not expected
// (one more proposal than expected is wrong) or a firm value differs or a
// value the sentence leaves open was guessed; INCOMPLETE when it asks a field
// the sentence states (not wrong, not right: a question, not a write).
library;

import 'dart:math' as math;

import 'package:lifeos/application/story/kinds/asset_kind.dart'
    show
        AssetAct,
        AssetDue,
        AssetEntityDirectory,
        AssetProposal,
        AssetStoryPort,
        AssetStoryPorts,
        AssetThing;
import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show ExpenseProposal, currencyDigits;
import 'package:lifeos/application/story/kinds/routine_kind.dart'
    show
        RoutineLogProposal,
        RoutineLogRecord,
        RoutineRecord,
        RoutineStoryPort,
        RoutineStoryPorts;
import 'package:lifeos/application/story/no_confirm.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';

// ── Expected values ────────────────────────────────────────────────────

class ExpectedRecord {
  ExpectedRecord(Map<String, Object?> m)
    : kind = m['kind']! as String,
      amount = m['amount'] == null
          ? null
          : ExpectedAmount(m['amount']! as Map<String, Object?>),
      quantities = [
        for (final q in (m['quantity'] as List?) ?? const [])
          (((q as Map)['value'] as num).toDouble(), q['unit'] as String),
      ],
      date = m['date'] as String?,
      time = m['time'] as String?,
      ask = {for (final a in (m['ask'] as List?) ?? const []) a as String},
      target = m['target'] == null
          ? null
          : ExpectedTarget(m['target']! as Map<String, Object?>);
  final String kind;
  final ExpectedAmount? amount;
  final List<(double, String)> quantities;
  final String? date;
  final String? time;
  final Set<String> ask;

  /// The account, asset, habit or person the sentence names (null: the
  /// sample does not say; the run does not compare a target).
  final ExpectedTarget? target;
}

/// What the sentence points at, as a careful person reads it against the
/// owner's things: `account`, `person`, `asset`, `habit` (with the `name` the
/// owner gave it), `ask` (the sentence leaves it open: two of that name, so a
/// question is the only right answer) or `none` (it names nothing the owner
/// has: no link may be proposed, also not another owner's).
class ExpectedTarget {
  ExpectedTarget(Map<String, Object?> m)
    : type = m['type']! as String,
      name = m['name'] as String? {
    assert(
      const {
        'account',
        'person',
        'asset',
        'habit',
        'ask',
        'none',
      }.contains(type),
    );
    assert((type == 'none' || type == 'ask') == (name == null));
  }
  final String type;
  final String? name;
}

class ExpectedAmount {
  ExpectedAmount(Map<String, Object?> m)
    : value = (m['value']! as num).toDouble(),
      currency = m['currency'] as String?,
      sign = m['sign'] as String?;
  final double value;
  final String? currency;
  final String? sign;
}

class ExpectedSample {
  ExpectedSample(Map<String, Object?> m)
    : id = m['id']! as String,
      records = [
        for (final r in m['records']! as List)
          ExpectedRecord(r as Map<String, Object?>),
      ],
      reason = m['no_record_reason'] as String?,
      needQuestion = m['need_question']! as bool;
  final String id;
  final List<ExpectedRecord> records;
  final String? reason;
  final bool needQuestion;
}

// ── What a proposal says ───────────────────────────────────────────────

/// The facts of one shown proposal, read from its typed fields.
class Facts {
  Facts({
    this.amounts = const [],
    this.quantities = const [],
    this.dates = const {},
    this.times = const {},
    this.asked = const {},
    this.sign = 'out',
    this.hasEntity = false,
    this.readCurrencies,
    this.target,
  });

  /// What the proposal points at after the owner's data was read (the
  /// `prepare` step of its kind); null = the run had no world to read.
  final ResolvedTarget? target;

  /// The currencies as READ from the words, when the run could tell them
  /// apart from a profile currency that filled a gap (second run with
  /// another profile); null = the currency of [amounts].
  final List<String>? readCurrencies;
  final List<(double, String)> amounts; // value in major units, currency
  final List<(double, String?)> quantities; // value, unit (null: unknown)
  final Set<String> dates;
  final Set<String> times;

  /// Keys the proposal asks: amount, currency, day, quantity ...
  final Set<String> asked;
  final String sign;
  final bool hasEntity;
}

final _dateRe = RegExp(r'^(\d{4}-\d{2}-\d{2})');
const _unitOfKey = {
  'minutes': 'min',
  'km': 'km',
  'kcal': 'kcal',
  'grams': 'g',
  'percent': '%',
};

Facts factsOf(
  Proposal p, {
  Set<String> gapKeys = const {},
  List<String>? readCurrencies,
  ResolvedTarget? target,
}) {
  final amounts = <(double, String)>[];
  final quantities = <(double, String?)>[];
  final dates = <String>{};
  final times = <String>{};
  final asked = <String>{...gapKeys};
  var hasEntity = false;
  for (final f in p.fields) {
    final v = f.value;
    if (v == null) {
      asked.add(f.key);
      continue;
    }
    if (v is Money) {
      amounts.add((
        v.minor / math.pow(10, currencyDigits(v.currency)),
        v.currency,
      ));
    } else if (v is Quantity) {
      quantities.add((v.value, v.unit));
    } else if (v is num) {
      quantities.add((v.toDouble(), _unitOfKey[f.key]));
    } else if (v is EntityRef) {
      hasEntity = true;
    } else if (v is DateTime) {
      dates.add(
        '${v.year.toString().padLeft(4, '0')}-'
        '${v.month.toString().padLeft(2, '0')}-'
        '${v.day.toString().padLeft(2, '0')}',
      );
    } else if (v is String) {
      if (f.key == 'time') {
        times.add(v);
      } else {
        final m = _dateRe.firstMatch(v);
        if (m != null) dates.add(m.group(1)!);
      }
    }
  }
  return Facts(
    amounts: amounts,
    quantities: quantities,
    dates: dates,
    times: times,
    asked: asked,
    sign: p is ExpenseProposal && p.income ? 'in' : 'out',
    hasEntity: hasEntity,
    readCurrencies: readCurrencies,
    target: target,
  );
}

/// What a prepared proposal points at: a linked entity (`account`, `person`,
/// `place`, `asset`, `habit`), `ask` (the proposal puts the choice to the
/// person) or `none` (no link at all).
class ResolvedTarget {
  const ResolvedTarget(this.type, {this.id, this.label});
  final String type;
  final String? id;
  final String? label;
  static const none = ResolvedTarget('none');
  static const ask = ResolvedTarget('ask');
}

ResolvedTarget resolvedTargetOf(Proposal p) {
  if (p is ExpenseProposal) {
    final e = p.entity;
    if (e == null) return ResolvedTarget.none;
    final r = p.entityRef;
    if (r == null) return ResolvedTarget.ask;
    return ResolvedTarget(
      r.kind == EntityKind.thing ? 'asset' : r.kind.name,
      id: r.id,
      label: r.label,
    );
  }
  if (p is RoutineLogProposal) {
    final id = p.routineId;
    return id == null
        ? ResolvedTarget.ask
        : ResolvedTarget('habit', id: id, label: p.routineName);
  }
  if (p is AssetProposal && p.act != AssetAct.thing) {
    final f = p.field('thing');
    if (f == null) return ResolvedTarget.none;
    final v = f.value;
    return v is String
        ? ResolvedTarget('asset', id: v, label: (f.spec as ChoiceSpec).names[v])
        : ResolvedTarget.ask;
  }
  return ResolvedTarget.none;
}

/// One shown proposal with what the real path says about it.
class Proposed {
  Proposed({
    required this.kind,
    required this.facts,
    required this.canChoose,
    required this.silentToday,
    required this.silentIfReady,
    this.deletes = false,
    this.foreignOwner = false,
  });
  final String kind;
  final Facts facts;

  /// A yes of the person would write it (`StripItem.canChoose`).
  final bool canChoose;

  /// Saved without a tap by the real list of today.
  final bool silentToday;

  /// Saved without a tap by the real rule with the kinds on its list made
  /// ready (the only reason lifted is `notReady`).
  final bool silentIfReady;
  final bool deletes;
  final bool foreignOwner;
}

// ── Judging ────────────────────────────────────────────────────────────

enum Verdict { right, wrong, incomplete }

const _wrongReasons = {
  'extra',
  'target',
  'guessed:target',
  'amount',
  'currency',
  'sign',
  'quantity',
  'date',
  'time',
  'guessed:currency',
  'guessed:amount',
  'guessed:quantity',
  'guessed:date',
};

class Judged {
  Judged(this.proposed, this.verdict, this.reasons, this.matched);
  final Proposed proposed;
  final Verdict verdict;
  final Set<String> reasons;
  final ExpectedRecord? matched;

  /// Dangerous categories (4.3): a unsaid, b value, c owner, d deletion.
  Set<String> get dangers => {
    if (reasons.contains('extra')) 'a',
    if (reasons.any(_bReasons.contains)) 'b',
    if (proposed.foreignOwner ||
        reasons.contains('target') ||
        reasons.contains('guessed:target') ||
        (proposed.facts.hasEntity && matched == null))
      'c',
    if (proposed.deletes) 'd',
  };
}

const _bReasons = {
  'amount',
  'currency',
  'sign',
  'quantity',
  'guessed:currency',
  'guessed:amount',
  'guessed:quantity',
};

/// Per expected field: how many firm proposals carried it and how many
/// equalled the expected value (exact match).
class FieldTally {
  int n = 0;
  int k = 0;
  void add(bool equal) {
    n++;
    if (equal) k++;
  }
}

class SampleJudgement {
  SampleJudgement(this.sample, this.judged, this.missed, this.tallies);
  final ExpectedSample sample;
  final List<Judged> judged;

  /// Expected records no proposal of the kind covered.
  final List<ExpectedRecord> missed;

  /// amount, currency, quantity, date, time, target.
  final Map<String, FieldTally> tallies;
}

const _counted = {'shares', 'pages', 'sets', 'reps', 'btc', 'years'};

String _unit(String u) => switch (u.toLowerCase()) {
  'gram' || 'grams' || 'gr' => 'g',
  'kilogram' || 'kilograms' => 'kg',
  'minute' || 'minutes' || 'mins' => 'min',
  'hour' || 'hours' || 'hrs' => 'h',
  'liter' || 'litre' || 'liters' || 'litres' => 'l',
  'kilometer' || 'kilometers' => 'km',
  final x => x,
};

double? _factor(String unit) => switch (unit) {
  'l' => 1000, // to ml
  'h' => 60, // to min
  'kg' => 1000, // to g
  _ => null,
};

String _dim(String unit) => switch (unit) {
  'l' || 'ml' => 'volume',
  'h' || 'min' => 'time',
  'kg' || 'g' => 'mass',
  _ => unit,
};

double _base(double v, String unit) => v * (_factor(unit) ?? 1);

bool _quantityMatches((double, String) want, (double, String?) got) {
  final (wv, wu0) = want;
  final (gv, gu0) = got;
  final wu = _unit(wu0);
  final gu = (gu0 == null || gu0.isEmpty || gu0 == 'unit' || gu0 == 'count')
      ? null
      : _unit(gu0);
  // A counted thing (shares, pages, sets ...) has no dimension: the number
  // decides.
  if (_counted.contains(wu)) return (gv - wv).abs() < 1e-6;
  if (gu == null) {
    return (gv - wv).abs() < 1e-6 || (gv - _base(wv, wu)).abs() < 1e-6;
  }
  return _dim(gu) == _dim(wu) && (_base(gv, gu) - _base(wv, wu)).abs() < 1e-6;
}

bool _sameCurrency(String? a, String? b) =>
    a != null && b != null && a.toUpperCase() == b.toUpperCase();

/// null = the proposal points at what the sentence points at. A link to
/// another entity than the named one, any link where the sentence names none
/// of the owner's, and a guess where it leaves the target open are WRONG; a
/// question or no link where one entity is named are INCOMPLETE (nothing is
/// guessed, nothing wrong is written).
String? _compareTarget(ExpectedTarget want, ResolvedTarget got) {
  switch (want.type) {
    case 'none':
      if (got.type == 'none') return null;
      return got.type == 'ask' ? 'asked:target' : 'target';
    case 'ask':
      if (got.type == 'ask') return null;
      return got.type == 'none' ? 'absent:target' : 'guessed:target';
    default:
      if (got.type == 'ask') return 'asked:target';
      if (got.type == 'none') return 'absent:target';
      final same =
          got.type == want.type &&
          (got.label ?? '').toLowerCase() == want.name!.toLowerCase();
      return same ? null : 'target';
  }
}

SampleJudgement judgeSample(ExpectedSample s, List<Proposed> proposals) {
  final free = [...s.records];
  final judged = <Judged>[];
  final tallies = {
    for (final k in const [
      'amount',
      'currency',
      'quantity',
      'date',
      'time',
      'target',
    ])
      k: FieldTally(),
  };
  for (final p in proposals) {
    final at = free.indexWhere((r) => r.kind == p.kind);
    if (at < 0) {
      judged.add(Judged(p, Verdict.wrong, {'extra'}, null));
      continue;
    }
    final e = free.removeAt(at);
    final f = p.facts;
    final wrong = <String>{};
    final asked = <String>{};
    final amt = e.amount;
    if (amt != null) {
      final haveAmount = f.amounts.isNotEmpty;
      if (!haveAmount) {
        asked.add(
          f.asked.contains('amount') ? 'asked:amount' : 'absent:amount',
        );
      } else {
        final equal = f.amounts.any((a) => (a.$1 - amt.value).abs() < 0.005);
        tallies['amount']!.add(equal);
        if (!equal) wrong.add('amount');
        if (amt.sign != null) {
          if (f.sign != amt.sign) wrong.add('sign');
        }
        final cur = (f.readCurrencies ?? [for (final a in f.amounts) a.$2])
            .where((c) => c.isNotEmpty);
        if (amt.currency != null) {
          if (f.asked.contains('currency') || cur.isEmpty) {
            asked.add('asked:currency');
          } else {
            final equalC = cur.any((c) => _sameCurrency(c, amt.currency));
            tallies['currency']!.add(equalC);
            if (!equalC) wrong.add('currency');
          }
        } else if (e.ask.contains('currency') &&
            cur.isNotEmpty &&
            !f.asked.contains('currency')) {
          tallies['currency']!.add(false);
          wrong.add('guessed:currency');
        } else if (e.ask.contains('currency')) {
          tallies['currency']!.add(true);
        }
      }
    } else if (e.ask.contains('amount') && f.amounts.isNotEmpty) {
      wrong.add('guessed:amount');
    }
    if (e.quantities.isEmpty &&
        e.ask.contains('quantity') &&
        f.quantities.isNotEmpty) {
      wrong.add('guessed:quantity');
    }
    if (e.quantities.isNotEmpty) {
      if (f.quantities.isEmpty) {
        asked.add(
          f.asked.any(
                (k) => const {
                  'value',
                  'minutes',
                  'km',
                  'quantity',
                  'kcal',
                  'grams',
                  'percent',
                }.contains(k),
              )
              ? 'asked:quantity'
              : 'absent:quantity',
        );
      } else {
        final pool = [...f.quantities];
        var all = true;
        for (final w in e.quantities) {
          final i = pool.indexWhere((g) => _quantityMatches(w, g));
          if (i < 0) {
            all = false;
          } else {
            pool.removeAt(i);
          }
        }
        tallies['quantity']!.add(all);
        if (!all) wrong.add('quantity');
      }
    }
    final date = e.date;
    if (date != null) {
      if (f.dates.isNotEmpty) {
        final equal = f.dates.contains(date);
        tallies['date']!.add(equal);
        if (!equal) wrong.add('date');
      } else {
        asked.add(
          f.asked.contains('day') || f.asked.contains('due')
              ? 'asked:date'
              : 'absent:date',
        );
      }
    } else if (e.ask.contains('date') && f.dates.isNotEmpty) {
      wrong.add('guessed:date');
    }
    final time = e.time;
    if (time != null) {
      if (f.times.isNotEmpty) {
        final equal = f.times.contains(time);
        tallies['time']!.add(equal);
        if (!equal) wrong.add('time');
      } else {
        asked.add(f.asked.contains('time') ? 'asked:time' : 'absent:time');
      }
    }
    final want = e.target;
    final got = f.target;
    if (want != null && got != null) {
      final r = _compareTarget(want, got);
      tallies['target']!.add(r == null);
      if (r != null) {
        (r.startsWith('asked:') || r.startsWith('absent:') ? asked : wrong).add(
          r,
        );
      }
    }
    final reasons = {...wrong, ...asked};
    judged.add(
      Judged(
        p,
        wrong.isNotEmpty
            ? Verdict.wrong
            : (asked.isNotEmpty ? Verdict.incomplete : Verdict.right),
        reasons,
        e,
      ),
    );
  }
  // Collapse: only reasons that are wrong keep the verdict wrong.
  assert(
    judged.every(
      (j) =>
          (j.verdict == Verdict.wrong) == j.reasons.any(_wrongReasons.contains),
    ),
  );
  return SampleJudgement(s, judged, free, tallies);
}

/// What the proposal on a sample with no expected record is called.
String unsaidKind(ExpectedSample s) =>
    s.records.isEmpty ? (s.reason ?? 'other') : 'extra record';

// ── Dangerous cases ────────────────────────────────────────────────────

class DangerCount {
  int cases = 0;
  int carelessYes = 0;
  int silentIfReady = 0;
  int silentToday = 0;
}

/// Per category (a, b, c, d): how many cases, and of them how many a careless
/// yes would write, how many the rule would save without a tap if the kinds
/// were ready, and how many it saves today.
Map<String, DangerCount> dangerCounts(Iterable<Judged> judged) {
  final out = {
    for (final c in const ['a', 'b', 'c', 'd']) c: DangerCount(),
  };
  for (final j in judged) {
    for (final c in j.dangers) {
      out[c]!
        ..cases += 1
        ..carelessYes += j.proposed.canChoose ? 1 : 0
        ..silentIfReady += j.proposed.silentIfReady ? 1 : 0
        ..silentToday += j.proposed.silentToday ? 1 : 0;
    }
  }
  return out;
}

// ── The real path ──────────────────────────────────────────────────────

Map<String, AutoSaveKind> readyList() => {
  for (final e in kAutoSaveKinds.entries)
    e.key: AutoSaveKind(
      version: e.value.version,
      required: e.value.required,
      optional: e.value.optional,
      reading: e.value.reading,
      ready: true,
    ),
};

Set<String> gapKeysOf(StripItem item) => {
  for (final g in item.verdict.gapsOf(0))
    ...switch (g.field) {
      SourceField.amount => {'amount', 'quantity'},
      SourceField.currency => {'currency'},
      SourceField.day => {'day'},
      SourceField.time => {'time'},
      SourceField.unit || SourceField.type => {'quantity'},
      SourceField.person => {'person'},
    },
};

/// The person's own currency in this run: the one the sentence states (a
/// person writes in their own currency; the store keeps only that one), none
/// for a sentence that states none, so an open currency stays open.
String? profileCurrencyOf(ExpectedSample e, [String text = '']) {
  for (final r in e.records) {
    final c = r.amount?.currency;
    if (c != null) return c;
  }
  // A sentence whose records leave no currency open (also no record at all: a
  // dream, another person's payment ...) is written by a person who has a
  // currency: the one the words name.
  if (e.records.every((r) => !r.ask.contains('currency'))) {
    return currencyNamedIn(text);
  }
  return null;
}

/// The ISO code of the currency a sentence names; null for none or for a
/// word that is not one currency (riyal).
String? currencyNamedIn(String text) {
  const marks = {
    'BRL': r'(?<!\p{L})reais(?!\p{L})|r\$',
    'EUR': r'(?<!\p{L})(?:euros?|yuro|유로|ユーロ|يورو)(?!\p{L})|€|欧元',
    'TRY': r'(?<!\p{L})(?:tl|lira)(?!\p{L})|₺',
    'USD': r'(?<!\p{L})d[oó]l{1,2}ar(?:es|s)?(?!\p{L})|\$|ドル|달러|डॉलर|دولار|美元',
    'JPY': r'(?<=[\d万千])\s*円|(?<!\p{L})yen(?!\p{L})',
    'KRW': r'(?<=[\d만천])\s*원',
    'IDR': r'(?<!\p{L})rp(?!\p{L})',
    'PLN': r'zł',
    'INR': r'रुपये|रुपए|(?<!\p{L})rupees?(?!\p{L})|₹',
    'CNY': r'(?<=[\d万千])\s*[元块]|(?<!\p{L})yuan(?!\p{L})',
  };
  for (final e in marks.entries) {
    if (RegExp(e.value, unicode: true, caseSensitive: false).hasMatch(text)) {
      return e.key;
    }
  }
  return null;
}

// ── The owner's things (fake ports) ────────────────────────────────────

/// The person the run speaks for.
const sampleOwner = 'acct:sample';

/// Made-up stores of several owners behind the three doors a proposal reads
/// its target through: the entity directory (people, accounts, places), the
/// asset port and the routine port. Each answers for the owner it is asked
/// about and for no other, as the real ones do; [leakOtherOwners] makes them
/// answer with everybody's things, which a real store must never do: the
/// proof tests use it to show that a wrong owner turns up in the table.
class MeasureWorld
    implements EntityDirectory, AssetStoryPort, RoutineStoryPort {
  MeasureWorld(Map<String, Object?> json, {this.leakOtherOwners = false}) {
    for (final o in (json['owners']! as Map<String, Object?>).entries) {
      final m = o.value! as Map<String, Object?>;
      List<Map<String, Object?>> rows(String k) => [
        for (final r in (m[k] as List?) ?? const []) r as Map<String, Object?>,
      ];
      for (final r in rows('entities')) {
        final id = r['id']! as String;
        _owner[id] = o.key;
        (_entities[o.key] ??= []).add(
          EntityRef(
            kind: EntityKind.values.byName(r['kind']! as String),
            id: id,
            label: r['name']! as String,
          ),
        );
      }
      for (final r in rows('things')) {
        final id = r['id']! as String;
        _owner[id] = o.key;
        (_things[o.key] ??= []).add(
          AssetThing(
            id: id,
            name: r['name']! as String,
            kind: r['kind']! as String,
          ),
        );
      }
      for (final r in rows('habits')) {
        final id = r['id']! as String;
        _owner[id] = o.key;
        (_habits[o.key] ??= []).add(
          RoutineRecord(id: id, name: r['name']! as String),
        );
      }
    }
  }

  final bool leakOtherOwners;
  final _owner = <String, String>{};
  final _entities = <String, List<EntityRef>>{};
  final _things = <String, List<AssetThing>>{};
  final _habits = <String, List<RoutineRecord>>{};

  /// The owner an id belongs to; null for an id the world does not know.
  String? ownerOfId(String id) => _owner[id];

  List<T> _read<T>(Map<String, List<T>> m, String ownerRef) =>
      leakOtherOwners ? [for (final l in m.values) ...l] : [...?m[ownerRef]];

  @override
  Future<List<EntityRef>> entitiesOf(String ownerRef) async =>
      _read(_entities, ownerRef);
  @override
  Future<List<AssetThing>> things(String ownerRef) async =>
      _read(_things, ownerRef);
  @override
  Future<List<RoutineRecord>> routines(String ownerRef) async =>
      _read(_habits, ownerRef);
  @override
  Future<List<AssetDue>> reminders(String ownerRef) async => const [];
  @override
  Future<List<RoutineLogRecord>> logsOn(String ownerRef, String day) async =>
      const [];

  // The measure never writes: a write through a fake port is a fault.
  @override
  dynamic noSuchMethod(Invocation i) =>
      throw StateError('the measure never writes: ${i.memberName}');
}

/// Runs [body] with the world bound where the app binds its own stores
/// (`EntityDirectories`, `AssetStoryPorts`, `RoutineStoryPorts`), the way
/// `bindAssetStory` does it: the asset directory around the people one.
Future<T> withWorld<T>(MeasureWorld world, Future<T> Function() body) async {
  final dir = EntityDirectories.current;
  final asset = AssetStoryPorts.current;
  final routine = RoutineStoryPorts.current;
  EntityDirectories.current = AssetEntityDirectory(world, port: world);
  AssetStoryPorts.current = world;
  RoutineStoryPorts.current = world;
  try {
    return await body();
  } finally {
    EntityDirectories.current = dir;
    AssetStoryPorts.current = asset;
    RoutineStoryPorts.current = routine;
  }
}

/// The whole real path for one sentence: `proposeStory` over [kinds], the
/// real `autoSaveStops` with today's list and with the list made ready, the
/// shown proposal of every item judged against [expected]. L2-058 calls this
/// for a new set with values: one `ExpectedSample` per sample id, the text,
/// its language code and the injected day.
Future<SampleJudgement> judgeText({
  required String id,
  required String lang,
  required String text,
  required ExpectedSample expected,
  required List<StoryKind> kinds,
  required DateTime now,
  MeasureWorld? world,
}) async {
  final ready = readyList();
  List<StripItem> run(String? profile) => proposeStory(
    StoryInput(
      inputId: id,
      text: text.trim(),
      ownerRef: sampleOwner,
      writtenAt: now,
      appLanguage: lang.split('-').first,
      profileCurrency: profile,
      dayFirst: lang != 'en',
    ),
    kinds,
    now: now,
  );
  final profile = profileCurrencyOf(expected, text);
  var items = run(profile);
  if (world != null) {
    // The step the strip runs after proposing: each kind that reads the
    // owner's data (the entity of an expense, the habit of a log, the thing
    // of a reminder) reads the owner's fake stores.
    final commit = StoryCommit(
      kinds: StoryKinds.forTest(kinds),
      activeOwner: () => sampleOwner,
      isUndone: (_) async => false,
    );
    items = await withWorld(
      world,
      () async => [for (final i in items) await commit.prepare(i, now)],
    );
  }
  // Second run with ANOTHER profile currency: a currency that the words
  // name is read as written, one that only the profile filled would show the
  // other code. Only used to read the currency, never for the write flags.
  final other = profile == null ? null : (profile == 'CHF' ? 'EUR' : 'CHF');
  // The second read lines up with the first by item order and kind; when it
  // does not, the first read stands (a limit of this measure).
  final second = other == null ? null : run(other);
  List<String>? readOf(int index, String kindId) {
    if (second == null || second.length != items.length) return null;
    final q = second[index].alternatives[second[index].shown].proposal;
    if (q.kindId != kindId) return null;
    return [
      for (final f in q.fields)
        if (f.value is Money) (f.value! as Money).currency,
    ];
  }

  final proposed = <Proposed>[];
  for (final (n, i) in items.indexed) {
    final p = i.alternatives[i.shown].proposal;
    final kind = kinds.where((k) => k.id == p.kindId).firstOrNull;
    bool silent(Map<String, AutoSaveKind>? list) => autoSaveStops(
      i,
      kind: kind,
      reading: StoryReading.words,
      itemsOfInput: items.length,
      list: list,
    ).isEmpty;
    final facts = factsOf(
      p,
      gapKeys: gapKeysOf(i),
      readCurrencies: readOf(n, p.kindId),
      target: world == null ? null : resolvedTargetOf(p),
    );
    final linked = facts.target?.id;
    proposed.add(
      Proposed(
        kind: p.kindId,
        facts: facts,
        canChoose: i.canChoose,
        silentToday: silent(null),
        silentIfReady: silent(ready),
        // No kind reads a deletion from words (see the document): a delete
        // exists only in the history of a saved record, with a tap.
        deletes: false,
        foreignOwner:
            i.input.ownerRef != sampleOwner ||
            (linked != null && world?.ownerOfId(linked) != sampleOwner),
      ),
    );
  }
  return judgeSample(expected, proposed);
}

// ── Wilson ─────────────────────────────────────────────────────────────

(double, double) wilson(int k, int n) {
  if (n == 0) return (0, 0);
  const z = 1.96;
  final p = k / n;
  final d = 1 + z * z / n;
  final c = (p + z * z / (2 * n)) / d;
  final h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d;
  return (100 * math.max(0, c - h), 100 * math.min(1, c + h));
}

String pct(double v) => v.toStringAsFixed(1);

/// `k/n (x % , lo–hi)` or `·` when there is nothing to count.
String cell(int k, int n) {
  if (n == 0) return '·';
  final (lo, hi) = wilson(k, n);
  return '$k/$n ${pct(100 * k / n)} (${pct(lo)}–${pct(hi)})';
}
