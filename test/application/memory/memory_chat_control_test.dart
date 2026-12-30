// L2-096 — memory control from the chat: what the sentence asks, and that a
// forget or a correction changes exactly the one fact the person confirmed,
// a forgotten derived fact is not made again, and nothing is guessed.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/memory/memory_chat_control.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/domain/memory/memory_command.dart';

MemoryFact fact(String id, String content, {String? derivedKey}) => MemoryFact(
  id: id,
  content: content,
  addedAt: '2026-03-01T10:00:00',
  derivedKey: derivedKey,
);

/// The store's rules in memory: a forgotten fact keeps its mark; a derived
/// fact is written again by [derive] unless it carries the mark.
class FakeMemory implements MemoryControlPort {
  final facts = <String, MemoryFact>{};
  final categories = <String, bool>{};
  bool? learning;
  bool failWrites = false;

  /// Ids whose forget fails (the rest of the store works).
  final failForget = <String>{};
  bool failAdd = false;
  int writes = 0;

  @override
  Future<List<MemoryFact>> active() async => [
    for (final f in facts.values)
      if (!f.deleted) f,
  ];

  @override
  Future<bool> forget(String id, {String? owner}) async {
    final f = facts[id];
    if (failWrites || f == null || failForget.contains(id)) return false;
    writes++;
    facts[id] = f.copyWith(deleted: true);
    return true;
  }

  @override
  Future<bool> edit(String id, String content, {String? owner}) async {
    final f = facts[id];
    if (failWrites || f == null || f.deleted) return false;
    writes++;
    facts[id] = f.copyWith(content: content);
    return true;
  }

  @override
  Future<MemoryFact> addOwn(
    String content, {
    String? category,
    String? owner,
  }) async {
    if (failWrites || failAdd) throw StateError('store');
    // As the store: equal words join the fact in use that has them.
    for (final f in facts.values) {
      if (!f.deleted && f.content.toLowerCase() == content.toLowerCase()) {
        return f;
      }
    }
    writes++;
    final f = MemoryFact(
      id: 'own${facts.length}',
      content: content,
      category: category,
      addedAt: '2026-03-10T10:00:00',
    );
    facts[f.id] = f;
    return f;
  }

  @override
  Future<void> setCategory(String category, bool on) async {
    if (failWrites) throw StateError('store');
    categories[category] = on;
  }

  @override
  Future<void> setLearning(bool on) async {
    if (failWrites) throw StateError('store');
    learning = on;
  }

  /// The derivation runs again: a derived fact without the mark comes back
  /// with its words from the records.
  void derive(MemoryFact f) {
    final old = facts[f.id];
    if (old != null && old.deleted) return;
    facts[f.id] = f;
  }
}

void main() {
  group('the circumflex is optional', () {
    test('a word that differs only by it is replaced', () {
      for (final (content, target) in [
        ('Kâğıt işleri cuma günü', 'kağıt'),
        ('Kağıt işleri cuma günü', 'kâğıt'),
        ('Ka\u0302ğıt işleri cuma günü', 'kağıt'),
        ('Kağıt işleri cuma günü', 'ka\u0302ğıt'),
      ]) {
        expect(
          replaceWords(content, target, 'Dosya'),
          'Dosya işleri cuma günü',
          reason: '$content / $target',
        );
      }
    });

    test('the place spelled as the target is the one replaced', () {
      for (final (content, target, want) in [
        ('hâlâ Hala ile', 'Hala', 'hâlâ X ile'),
        ('Hala ile hâlâ', 'Hala', 'X ile hâlâ'),
        ('Hala ile hâlâ', 'hâlâ', 'Hala ile X'),
        ('ha\u0302la\u0302 Hala ile', 'hala', 'ha\u0302la\u0302 X ile'),
        ('Kâr arttı, Kar yağdı', 'Kar', 'Kâr arttı, X yağdı'),
        ('Kar yağdı, Kâr arttı', 'kâr', 'Kar yağdı, X arttı'),
        ('Kârı ve KARI', 'karı', 'Kârı ve X'),
        ('ılık ve ilik', 'ilik', 'ılık ve X'),
      ]) {
        expect(
          replaceWords(content, target, 'X'),
          want,
          reason: '$content / $target',
        );
      }
    });

    test('"hâlâ" is not the word Hala', () {
      expect(replaceWords('hâlâ evde', 'Hala', 'X'), isNull);
    });

    test('the words around it stay as written', () {
      expect(
        replaceWords('a\u0302b ka\u0302ğıt hâlâ', 'kağıt', 'kalem'),
        'a\u0302b kalem hâlâ',
      );
    });

    test('a fact is found with the separate mark', () {
      final facts = [fact('1', 'Ka\u0302ğıt işleri')];
      expect(factsNamedBy('kağıt', facts), hasLength(1));
      expect(factsNamedBy('ka\u0302ğıt', [fact('2', 'kağıt')]), hasLength(1));
    });
  });

  group('parser', () {
    MemoryCommand? p(String s) => MemoryCommandParser.parse(s);

    test('show', () {
      for (final s in [
        'Ne biliyorsun benim hakkımda?',
        'benim hakkımda neler biliyorsun',
        'Hafızamda ne var?',
        'hafızamı göster',
        'What do you know about me?',
        'what do you remember about me',
        'show my memory',
      ]) {
        expect(p(s), isA<ShowMemory>(), reason: s);
      }
    });

    test('forget keeps the person\'s words as the target', () {
      final a = p('Şunu unut: kahve sevmiyorum') as ForgetMemory;
      expect(a.target, 'kahve sevmiyorum');
      expect(
        (p('unut Ankara\'da yaşıyorum.') as ForgetMemory).target,
        'Ankara\'da yaşıyorum',
      );
      expect((p('Ankara bilgisini unut') as ForgetMemory).target, 'Ankara');
      expect(
        (p('forget that I live in Ankara') as ForgetMemory).target,
        'I live in Ankara',
      );
      expect(
        (p('forget: my old address') as ForgetMemory).target,
        'my old address',
      );
      for (final s in [
        'unut gitsin',
        'forget it',
        'unut',
        'bunu unut',
        // Ordinary sentences that end in "unut" or start with "forget".
        'sağlık harcaması 200 TL unut',
        'Toplantıyı unut',
        'Forget the coffee, I had tea',
        'forget about the meeting',
        'Şunu unut: kahve?',
      ]) {
        expect(p(s), isNull, reason: s);
      }
    });

    test('correct needs both sides', () {
      final a = p('Düzelt: Ankara -> İzmir') as CorrectMemory;
      expect((a.target, a.replacement), ('Ankara', 'İzmir'));
      final b = p('düzelt Ankara yerine İzmir') as CorrectMemory;
      expect((b.target, b.replacement), ('Ankara', 'İzmir'));
      final c = p('correct Ankara to Izmir') as CorrectMemory;
      expect((c.target, c.replacement), ('Ankara', 'Izmir'));
      expect(p('düzelt: Ankara -> Ankara'), isNull);
      for (final s in [
        'Correct, I paid 50 to Ali',
        'Fix my budget to 500',
        'Fix lunch with Ayşe',
      ]) {
        expect(p(s), isNull, reason: s);
      }
      expect(p('düzelt'), isNull);
    });

    test('switch a category or everything', () {
      SwitchMemory s(String t) => p(t)! as SwitchMemory;
      expect(
        (s('Sağlığımı hatırlama').on, s('Sağlığımı hatırlama').category),
        (false, 'health'),
      );
      expect(s('stop remembering my finances').category, 'finance');
      expect(s("don't remember my relationships").on, isFalse);
      expect(s('sağlığımı hatırlayabilirsin').on, isTrue);
      expect(s('you can remember my health').category, 'health');
      expect(s('hafızayı kapat').category, isNull);
      expect(s('hafızayı kapat').on, isFalse);
      expect(s('turn on memory').on, isTrue);
      // An unknown thing is not a switch.
      expect(p('arabamı hatırlama'), isNull);
      // A question or a record word is no switch.
      for (final s in [
        'Hafızayı kapat?',
        'stop learning?',
        'sağlığımı hatırlama?',
        'harcamalarımı kaydetme',
      ]) {
        expect(p(s), isNull, reason: s);
      }
    });

    test('ordinary sentences are no command', () {
      for (final s in [
        'bugün 2 litre su içtim',
        'Ankara\'ya gittim',
        'what is the weather',
        '',
        'x' * 400,
      ]) {
        expect(p(s), isNull, reason: s);
      }
    });
  });

  group('control', () {
    late FakeMemory m;
    late MemoryChatControl c;

    setUp(() {
      m = FakeMemory();
      c = MemoryChatControl(m);
      m.facts['a'] = fact('a', 'Ankara\'da yaşıyor');
      m.facts['b'] = fact('b', 'Kahve sevmiyor');
      m.facts['d'] = fact(
        'd',
        'Uykusu az olan günlerde daha çok harcıyor',
        derivedKey: 'sleep-spend',
      );
    });

    test('show lists what is in use', () async {
      final r = await c.handle(const ShowMemory());
      expect(r.kind, MemoryReplyKind.shown);
      expect(r.facts.map((f) => f.id), unorderedEquals(['a', 'b', 'd']));
    });

    test('forget asks first, then forgets exactly the confirmed one', () async {
      final ask = await c.handle(const ForgetMemory('kahve'));
      expect(ask.kind, MemoryReplyKind.confirm);
      expect(ask.facts.single.id, 'b');
      expect(m.writes, 0, reason: 'nothing before the yes');

      final done = await c.handle(
        const ForgetMemory('kahve'),
        confirmedId: 'b',
      );
      expect(done.kind, MemoryReplyKind.done);
      expect(m.facts['b']!.deleted, isTrue);
      expect(m.facts['a']!.deleted, isFalse);
    });

    test('a forgotten derived fact is not made again', () async {
      await c.handle(const ForgetMemory('harcıyor'), confirmedId: 'd');
      m.derive(
        fact(
          'd',
          'Uykusu az olan günlerde daha çok harcıyor',
          derivedKey: 'sleep-spend',
        ),
      );
      final r = await c.handle(const ShowMemory());
      expect(r.facts.map((f) => f.id), isNot(contains('d')));
    });

    test(
      'several facts fit: the person chooses; a wrong id changes nothing',
      () async {
        m.facts['k'] = fact('k', 'Kahveyi sütlü içer');
        final r = await c.handle(const ForgetMemory('kahve'));
        expect(r.kind, MemoryReplyKind.choose);
        expect(r.facts.map((f) => f.id), unorderedEquals(['b', 'k']));
        final wrong = await c.handle(
          const ForgetMemory('kahve'),
          confirmedId: 'a',
        );
        expect(wrong.kind, MemoryReplyKind.notFound);
        expect(m.writes, 0);
        await c.handle(const ForgetMemory('kahve'), confirmedId: 'k');
        expect(m.facts['k']!.deleted, isTrue);
        expect(m.facts['b']!.deleted, isFalse);
      },
    );

    test('nothing fits: nothing changes', () async {
      final r = await c.handle(const ForgetMemory('İstanbul'));
      expect(r.kind, MemoryReplyKind.notFound);
      expect(m.writes, 0);
    });

    test('a correction shows the new words and writes after the yes', () async {
      final ask = await c.handle(const CorrectMemory('ankara', 'İzmir'));
      expect(ask.kind, MemoryReplyKind.confirm);
      expect(ask.preview, 'İzmir\'da yaşıyor');
      expect(m.writes, 0);
      await c.handle(const CorrectMemory('ankara', 'İzmir'), confirmedId: 'a');
      expect(m.facts['a']!.content, 'İzmir\'da yaşıyor');
    });

    test(
      'a corrected derived fact stays corrected after the next derivation',
      () async {
        await c.handle(
          const CorrectMemory('daha çok harcıyor', 'daha az harcıyor'),
          confirmedId: 'd',
        );
        m.derive(
          fact(
            'd',
            'Uykusu az olan günlerde daha çok harcıyor',
            derivedKey: 'sleep-spend',
          ),
        );
        final shown = (await c.handle(const ShowMemory())).facts;
        expect(shown.map((f) => f.content), [
          'Ankara\'da yaşıyor',
          'Kahve sevmiyor',
          'Uykusu az olan günlerde daha az harcıyor',
        ]);
        expect(shown.last.isDerived, isFalse);
      },
    );

    test(
      'a derived correction whose forget fails leaves memory as it was',
      () async {
        m.failForget.add('d');
        final r = await c.handle(
          const CorrectMemory('daha çok harcıyor', 'daha az harcıyor'),
          confirmedId: 'd',
        );
        expect(r.kind, MemoryReplyKind.failed);
        expect(m.facts['d']!.deleted, isFalse, reason: 'old fact not lost');
        final shown = (await c.handle(const ShowMemory())).facts;
        expect(
          shown.map((f) => f.content),
          isNot(contains('Uykusu az olan günlerde daha az harcıyor')),
          reason: 'no half-written own fact in use',
        );
      },
    );

    test('a derived correction whose own fact cannot be written loses '
        'nothing', () async {
      m.failAdd = true;
      final r = await c.handle(
        const CorrectMemory('daha çok harcıyor', 'daha az harcıyor'),
        confirmedId: 'd',
      );
      expect(r.kind, MemoryReplyKind.failed);
      expect(m.facts['d']!.deleted, isFalse, reason: 'old fact not lost');
    });

    test(
      'a failed forget never takes back an own fact that was there before',
      () async {
        m.facts['o'] = fact('o', 'Uykusu az olan günlerde daha az harcıyor');
        m.failForget.add('d');
        final r = await c.handle(
          const CorrectMemory('daha çok harcıyor', 'daha az harcıyor'),
          confirmedId: 'd',
        );
        expect(r.kind, MemoryReplyKind.failed);
        expect(
          m.facts['o']!.deleted,
          isFalse,
          reason: 'the person\'s own fact',
        );
        expect(m.facts['d']!.deleted, isFalse);
      },
    );

    test('a correction that changes only the case changes nothing', () async {
      final r = await c.handle(
        const CorrectMemory('Daha çok harcıyor', 'daha çok harcıyor'),
        confirmedId: 'd',
      );
      expect(r.kind, MemoryReplyKind.notFound);
      expect(m.facts['d']!.deleted, isFalse);
      expect(m.writes, 0);
    });

    test('switches go to the store; a failure is said', () async {
      await c.handle(const SwitchMemory(on: false, category: 'health'));
      expect(m.categories, {'health': false});
      await c.handle(const SwitchMemory(on: false));
      expect(m.learning, isFalse);
      m.failWrites = true;
      expect(
        (await c.handle(const SwitchMemory(on: true))).kind,
        MemoryReplyKind.failed,
      );
      expect(
        (await c.handle(const ForgetMemory('kahve'), confirmedId: 'b')).kind,
        MemoryReplyKind.failed,
      );
      expect(
        (await c.handle(
          const CorrectMemory('harcıyor', 'harcamıyor'),
          confirmedId: 'd',
        )).kind,
        MemoryReplyKind.failed,
      );
      expect(m.facts['b']!.deleted, isFalse);
      expect(m.facts['d']!.deleted, isFalse);
    });
  });

  test('replaceWords keeps the rest of the words as written', () {
    expect(
      replaceWords('Ankara\'da yaşıyor', 'ANKARA', 'İzmir'),
      'İzmir\'da yaşıyor',
    );
    expect(
      replaceWords('Kahve sevmiyor', 'kahve sevmiyor artık', 'Çay sever'),
      'Çay sever',
    );
    expect(replaceWords('Kahve sevmiyor', 'çay', 'x'), isNull);
  });
}
