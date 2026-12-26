// L2-149: a measured comparison of the record search with and without the
// meaning part, on made-up records only (no person's data, nothing sent).
// Each question names the record that answers it, or none. "Found" means
// that record is among the first five hits; for a question with no answer,
// any hit is a wrong one. The numbers are written in
// docs/search/meaning-index-comparison.md; this test holds them.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/search/meaning/fake_meaning_provider.dart';
import 'package:lifeos/core/search/meaning/meaning_provider.dart';
import 'package:lifeos/core/search/meaning/meaning_vectors.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_fold.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';

const _owner = 'acct:sample';

/// Made-up records: id, kind, payload.
const List<(String, String, Map<String, Object?>)> kSampleRecords = [
  (
    'run1',
    'event',
    {
      'title': 'Sabah koşusu',
      'note': 'Sahilde 5 km koştum, dizim biraz ağrıdı',
    },
  ),
  ('run2', 'event', {'title': 'Evening run', 'note': 'Ran 8 km by the river'}),
  (
    'pharm',
    'movement',
    {
      'amountMinor': 18000,
      'currency': 'TRY',
      'direction': 'out',
      'category': 'Eczane',
      'note': 'Grip ilacı ve vitamin aldım',
    },
  ),
  (
    'rent',
    'movement',
    {
      'amountMinor': 2500000,
      'currency': 'TRY',
      'direction': 'out',
      'category': 'Kira',
      'note': 'Aralık ayı ev kirası ödendi',
    },
  ),
  (
    'grocery',
    'movement',
    {
      'amountMinor': 95000,
      'currency': 'TRY',
      'direction': 'out',
      'category': 'Market',
      'note': 'Haftalık alışveriş: süt, ekmek, peynir',
    },
  ),
  (
    'car',
    'event',
    {
      'title': 'Araba servisi',
      'note': 'Yağ değişimi ve fren balataları',
      'amount': 3200,
    },
  ),
  (
    'dentist',
    'event',
    {
      'title': 'Diş hekimi randevusu',
      'note': 'Dolgu yapıldı, iki hafta sonra kontrol',
    },
  ),
  (
    'pressure',
    'measurement',
    {
      'metric': 'tansiyon',
      'unit': 'mmHg',
      'value': 125,
      'note': 'Sabah ölçtüm, biraz yüksek',
    },
  ),
  (
    'sleep',
    'measurement',
    {'metric': 'uyku', 'unit': 'saat', 'value': 6, 'note': 'Gece sık uyandım'},
  ),
  (
    'weight',
    'measurement',
    {
      'metric': 'weight',
      'unit': 'kg',
      'value': 78,
      'note': 'Morning weigh-in after the holidays',
    },
  ),
  ('physics', 'event', {'title': 'Fizik dersi', 'courseId': 'c1'}),
  (
    'exam',
    'event',
    {'title': 'Matematik sınavı', 'note': 'Türev ve integral çalıştım'},
  ),
  (
    'mom',
    'event',
    {
      'title': 'Annemle kahvaltı',
      'note': 'Pazar günü annemi ziyaret ettim',
      'relatedIds': ['p1'],
    },
  ),
  (
    'birthday',
    'event',
    {'title': 'Ayşe doğum günü', 'note': 'Hediye olarak kitap aldım'},
  ),
  (
    'friend',
    'event',
    {'title': 'Coffee with Deniz', 'note': 'Talked about the new job offer'},
  ),
  (
    'salary',
    'movement',
    {
      'amountMinor': 6000000,
      'currency': 'TRY',
      'direction': 'in',
      'category': 'Maaş',
      'note': 'Aralık maaşı yattı',
    },
  ),
  (
    'stream',
    'movement',
    {
      'amountMinor': 23000,
      'currency': 'TRY',
      'direction': 'out',
      'category': 'Abonelik',
      'note': 'Dizi platformu aylık ödeme',
    },
  ),
  (
    'book',
    'event',
    {'title': 'Kitap okuma', 'note': 'Suç ve Ceza romanının yarısını bitirdim'},
  ),
  (
    'yoga',
    'event',
    {'title': 'Yoga', 'note': 'Esneme ve nefes çalışması 40 dakika'},
  ),
  (
    'flight',
    'movement',
    {
      'amountMinor': 210000,
      'currency': 'TRY',
      'direction': 'out',
      'category': 'Seyahat',
      'note': 'İzmir uçak bileti',
    },
  ),
  (
    'doctor',
    'event',
    {'title': 'Doctor visit', 'note': 'Blood test results were normal'},
  ),
  (
    'water',
    'measurement',
    {
      'metric': 'su',
      'unit': 'ml',
      'value': 2000,
      'note': 'Gün boyu iki litre içtim',
    },
  ),
  (
    'plant',
    'event',
    {'title': 'Bitkileri suladım', 'note': 'Balkondaki domatesler büyüyor'},
  ),
  (
    'meeting',
    'event',
    {'title': 'Proje toplantısı', 'note': 'Sunum yarına ertelendi'},
  ),
  (
    'gym',
    'event',
    {'title': 'Spor salonu', 'note': 'Bacak antrenmanı, squat ve deadlift'},
  ),
];

/// Group of a question.
enum QuestionGroup {
  /// The words of the record, as written.
  same,

  /// Other forms of the record's words, or question words around them.
  forms,

  /// Other words with the same meaning.
  synonyms,

  /// Nothing answers it.
  none,
}

/// Made-up questions: words, group, the record that answers it (null: none).
const List<(String, QuestionGroup, String?)> kSampleQuestions = [
  ('eczane', QuestionGroup.same, 'pharm'),
  ('kira', QuestionGroup.same, 'rent'),
  ('tansiyon', QuestionGroup.same, 'pressure'),
  ('yoga', QuestionGroup.same, 'yoga'),
  ('fizik', QuestionGroup.same, 'physics'),
  ('servis', QuestionGroup.same, 'car'),
  ('river', QuestionGroup.same, 'run2'),
  ('blood test', QuestionGroup.same, 'doctor'),
  ('uçak bileti', QuestionGroup.same, 'flight'),
  ('domates', QuestionGroup.same, 'plant'),
  ('ne zaman koştum', QuestionGroup.forms, 'run1'),
  ('koşu yaptığım gün', QuestionGroup.forms, 'run1'),
  ('running', QuestionGroup.forms, 'run2'),
  ('kiramı ne zaman ödedim', QuestionGroup.forms, 'rent'),
  ('ilaçlar', QuestionGroup.forms, 'pharm'),
  ('diş doktoru', QuestionGroup.forms, 'dentist'),
  ('annemi gördüğüm gün', QuestionGroup.forms, 'mom'),
  ('matematik çalışması', QuestionGroup.forms, 'exam'),
  ('weighed myself', QuestionGroup.forms, 'weight'),
  ('doğum günü hediyesi', QuestionGroup.forms, 'birthday'),
  ('maaşım yattı mı', QuestionGroup.forms, 'salary'),
  ('uçuş bileti', QuestionGroup.forms, 'flight'),
  ('domatesler ne durumda', QuestionGroup.forms, 'plant'),
  ('toplantı ertelendi mi', QuestionGroup.forms, 'meeting'),
  ('antrenman yaptım', QuestionGroup.forms, 'gym'),
  ('uykum nasıldı', QuestionGroup.forms, 'sleep'),
  ('roman', QuestionGroup.forms, 'book'),
  ('otomobil bakımı', QuestionGroup.synonyms, 'car'),
  ('kan tahlili', QuestionGroup.synonyms, 'doctor'),
  ('jogging', QuestionGroup.synonyms, 'run2'),
  ('pills', QuestionGroup.synonyms, 'pharm'),
  ('paycheck', QuestionGroup.synonyms, 'salary'),
  ('how much water did I drink', QuestionGroup.synonyms, 'water'),
  ('piyano dersi', QuestionGroup.none, null),
  ('yüzme havuzu', QuestionGroup.none, null),
  ('vergi iadesi', QuestionGroup.none, null),
  ('dog walk', QuestionGroup.none, null),
  ('konser bileti', QuestionGroup.none, null),
];

/// Per group: questions, found with the words only, found with meaning.
/// Per group: questions, found with the words, with the words less the
/// question words, and with meaning.
typedef GroupResult = ({int asked, int words, int quiet, int meaning});

/// Questions not answered right, for the report.
final List<String> misses = [];

Future<Map<QuestionGroup, GroupResult>> measure(SearchIndex index) async {
  final now = DateTime(2026, 12, 24, 12);
  final out = <QuestionGroup, GroupResult>{};
  for (final (text, group, want) in kSampleQuestions) {
    Future<bool> found(bool meaning, {bool quiet = false}) async {
      // The fair baseline: the words without the question words the vectors
      // leave out too.
      final raw = quiet
          ? searchTokens(
              text,
            ).where((t) => !kMeaningQuietWords.contains(t)).join(' ')
          : text;
      final hits = await searchRecords(
        index,
        raw: raw,
        now: now,
        owner: _owner,
        enabledMask: SearchSensitive.all,
        limit: 5,
        meaning: meaning,
      );
      final refs = [for (final h in hits.take(5)) h.ref];
      final ok = want == null ? refs.isEmpty : refs.contains(want);
      if (!ok) {
        misses.add(
          '${meaning ? 'meaning' : (quiet ? 'quiet' : 'words')} · $text · $refs',
        );
      }
      return ok;
    }

    final was = out[group] ?? (asked: 0, words: 0, quiet: 0, meaning: 0);
    out[group] = (
      asked: was.asked + 1,
      words: was.words + (await found(false) ? 1 : 0),
      quiet: was.quiet + (await found(false, quiet: true) ? 1 : 0),
      meaning: was.meaning + (await found(true) ? 1 : 0),
    );
  }
  return out;
}

void main() {
  late AppDatabase db;
  late DatabaseSearchRecordSource source;
  late SearchIndex index;

  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    for (final (id, kind, payload) in kSampleRecords) {
      await db
          .into(db.records)
          .insert(
            RecordsCompanion.insert(
              id: id,
              ownerRef: const Value(_owner),
              sourceRef: 'new/$id',
              kind: kind,
              kindVersion: 2,
              occurredAt: 0,
              recordedAt: 1,
              localDay: '2026-12-20',
              utcOffsetMinutes: 180,
              source: 'test',
              payload: jsonEncode(payload),
            ),
          );
    }
    source = DatabaseSearchRecordSource(db);
    index = SearchIndex(source, meaning: const LocalGramEmbedder());
  });

  tearDown(() async {
    index.dispose();
    await source.close();
    await db.close();
  });

  test('every sample record is a document', () async {
    await index.search(
      const SearchQuery(text: 'yoga'),
      owner: _owner,
      enabledMask: SearchSensitive.all,
    );
    expect(index.debugDocumentCount, kSampleRecords.length);
    for (final (_, _, want) in kSampleQuestions) {
      if (want != null) {
        expect(kSampleRecords.map((r) => r.$1), contains(want));
      }
    }
  });

  test('measured (L2-190): the stand-in service behind the consent', () async {
    final remote = SearchIndex(
      source,
      meaning: RemoteMeaningEmbedder(
        FakeMeaningProvider(),
        activeAccount: () => _owner,
        generation: () => 0,
        allowed: (_) => true,
      ),
    );
    addTearDown(remote.dispose);
    misses.clear();
    final local = await measure(index);
    misses.clear();
    final service = await measure(remote);
    final lines = [
      '| group | questions | words | on the phone | stand-in service |',
      '|---|---|---|---|---|',
      for (final MapEntry(:key, :value) in service.entries)
        '| ${key.name} | ${value.asked} | ${value.words} | '
            '${local[key]!.meaning} | ${value.meaning} |',
    ];
    // The measured numbers are the output of this test.
    // ignore: avoid_print
    print(
      [...lines, ...misses.where((m) => m.startsWith('meaning'))].join('\n'),
    );
    expect({
      for (final MapEntry(:key, :value) in service.entries)
        key.name: [value.asked, value.words, value.meaning],
    }, kMeasuredRemote);
  });

  test('measured: words only against words and meaning', () async {
    final result = await measure(index);
    final lines = [
      '| group | questions | words | words less question words | words and meaning |',
      '|---|---|---|---|---|',
      for (final MapEntry(:key, :value) in result.entries)
        '| ${key.name} | ${value.asked} | ${value.words} | ${value.quiet} | ${value.meaning} |',
    ];
    // The measured numbers are the output of this test.
    // ignore: avoid_print
    print(
      [...lines, ...misses.where((m) => m.startsWith('meaning'))].join('\n'),
    );
    expect({
      for (final MapEntry(:key, :value) in result.entries)
        key.name: [value.asked, value.words, value.quiet, value.meaning],
    }, kMeasured);
  });
}

/// The numbers of docs/search/meaning-index-comparison.md:
/// group: [questions, found with the words, with the words less the question
/// words, with words and meaning].
const Map<String, List<int>> kMeasured = {
  'same': [10, 10, 10, 10],
  'forms': [17, 1, 3, 13],
  'synonyms': [6, 0, 0, 0],
  'none': [5, 5, 5, 3],
};

/// L2-190, docs/search/meaning-index-comparison.md: group: [questions,
/// found with the words, with words and the stand-in service's meaning].
const Map<String, List<int>> kMeasuredRemote = {
  'same': [10, 10, 10],
  'forms': [17, 1, 13],
  'synonyms': [6, 0, 5],
  'none': [5, 5, 3],
};
