// F0.3 — anlatı şeması doğrulama sözleşmesi (docs/design/anlati-alan-mentor.md §3).
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/narrative/narrative_item.dart';

void main() {
  final today = DateTime(2026, 10, 31);
  _gatewayTextTests();

  Map<String, dynamic> item(Map<String, dynamic> overrides) => {
    'kind': 'water_ml',
    'value': 500,
    'date': '2026-10-31',
    'confidence': 0.9,
    'span': 'su 500',
    ...overrides,
  };

  NarrativeItem? validate(Map<String, dynamic> raw, [List<String>? why]) =>
      validateNarrativeItem(
        raw,
        today: today,
        source: NarrativeSource.aiInferred,
        reason: why,
      );

  String? whyRejected(Map<String, dynamic> raw) {
    final why = <String>[];
    expect(validate(raw, why), isNull);
    return why.single;
  }

  group('validateNarrativeItem', () {
    test('geçerli ölçüm öğesi alan ve birimi kayıttan alır', () {
      final it = validate(item({}))!;
      expect(it.domain, NarrativeDomain.nutrition);
      expect(it.unit, 'ml');
      expect(it.value, 500);
      expect(it.date, today);
      expect(it.isLowConfidence, isFalse);
    });

    test('kayıt dışı tür reddedilir — serbest tür yok', () {
      expect(whyRejected(item({'kind': 'blood_pressure'})), 'unknown_kind');
    });

    test('alan uyuşmazlığı reddedilir', () {
      expect(whyRejected(item({'domain': 'finance'})), 'domain_mismatch');
    });

    test('gelecek tarih ve takvim dışı gün reddedilir', () {
      expect(whyRejected(item({'date': '2026-11-01'})), 'future_date');
      expect(whyRejected(item({'date': '2026-02-30'})), 'date');
      expect(whyRejected(item({'date': '31.10.2026'})), 'date');
    });

    test('dünün tarihi kabul edilir', () {
      expect(
        validate(item({'date': '2026-10-30'}))!.date,
        DateTime(2026, 10, 30),
      );
    });

    test('güven 0..1 dışında ya da sayı değilse reddedilir', () {
      expect(whyRejected(item({'confidence': 1.2})), 'confidence');
      expect(whyRejected(item({'confidence': -0.1})), 'confidence');
      expect(whyRejected(item({'confidence': '0.9'})), 'confidence');
      expect(whyRejected(item({'confidence': double.nan})), 'confidence');
    });

    test('kaynak parça boş ya da çok uzunsa reddedilir', () {
      expect(whyRejected(item({'span': '  '})), 'span');
      expect(
        whyRejected(item({'span': 'x' * (kNarrativeSpanMax + 1)})),
        'span_length',
      );
    });

    test('aralık, tamsayı ve birim kuralları', () {
      expect(whyRejected(item({'kind': 'sleep_hours', 'value': 25})), 'range');
      expect(whyRejected(item({'kind': 'expense', 'value': 0})), 'range');
      expect(
        whyRejected(item({'kind': 'mood_score', 'value': 3.5})),
        'integer',
      );
      expect(whyRejected(item({'kind': 'steps', 'value': 1200.5})), 'integer');
      expect(whyRejected(item({'unit': 'l'})), 'unit');
      expect(whyRejected(item({'value': double.infinity})), 'value');
      expect(whyRejected(item({'value': '500'})), 'value');
    });

    test('not türü metin ister, değer kabul etmez', () {
      final note = validate({
        'kind': 'relationship_note',
        'text': ' Annemle uzun konuştuk ',
        'date': '2026-10-31',
        'confidence': 0.8,
        'span': 'annemle uzun konuştuk',
      })!;
      expect(note.domain, NarrativeDomain.relationships);
      expect(note.text, 'Annemle uzun konuştuk');
      expect(note.value, isNull);
      expect(note.unit, isNull);

      expect(
        whyRejected({
          'kind': 'work_note',
          'value': 3,
          'text': 'toplantı',
          'date': '2026-10-31',
          'confidence': 0.8,
          'span': 'toplantı',
        }),
        'value_on_note',
      );
      expect(
        whyRejected({
          'kind': 'free_note',
          'date': '2026-10-31',
          'confidence': 0.8,
          'span': 'x',
        }),
        'text',
      );
      expect(
        whyRejected({
          'kind': 'free_note',
          'text': 'x' * (kNarrativeTextMax + 1),
          'date': '2026-10-31',
          'confidence': 0.8,
          'span': 'x',
        }),
        'text_length',
      );
    });

    test('düşük güven eşiği', () {
      expect(validate(item({'confidence': 0.59}))!.isLowConfidence, isTrue);
      expect(validate(item({'confidence': 0.6}))!.isLowConfidence, isFalse);
    });

    test('toJson geri doğrulanabilir', () {
      final it = validate(item({}))!;
      final again = validate(it.toJson())!;
      expect(again.toJson(), it.toJson());
    });
  });

  group('NarrativeParseResult.fromGatewayJson', () {
    test('geçerliler alınır, geçersizler sayılır, soru taşınır', () {
      final r = NarrativeParseResult.fromGatewayJson({
        'items': [
          item({}),
          item({'kind': 'made_up'}),
          'not a map',
          item({'kind': 'expense', 'value': 45, 'span': 'kahve 45'}),
        ],
        'question': ' 45 kahve için mi? ',
      }, today: today);
      expect(r.items.map((i) => i.kind), ['water_ml', 'expense']);
      expect(r.rejected, 2);
      expect(r.question, '45 kahve için mi?');
      expect(
        r.items.every((i) => i.source == NarrativeSource.aiInferred),
        isTrue,
      );
    });

    test('bozuk yapı boş sonuç verir, istisna fırlatmaz', () {
      final r = NarrativeParseResult.fromGatewayJson({
        'items': 'x',
        'question': '',
      }, today: today);
      expect(r.items, isEmpty);
      expect(r.rejected, 0);
      expect(r.question, isNull);
    });
  });

  group('narrativeItemFromCapture (L3 adaptörü)', () {
    List<NarrativeItem?> adapt(String input) => [
      for (final e in parseQuickCapture(input))
        narrativeItemFromCapture(e, today),
    ];

    test('L3 türleri birleşik şemaya eşlenir', () {
      final items = adapt(
        'su 500 ml, 7 saat uyudum, 30 dk yürüyüş',
      ).whereType<NarrativeItem>().toList();
      expect(
        items.map((i) => i.kind),
        containsAll(['water_ml', 'sleep_hours', 'workout_minutes']),
      );
      expect(
        items.every((i) => i.source == NarrativeSource.deterministic),
        isTrue,
      );
      expect(items.every((i) => i.date == today), isTrue);
    });

    test('anlaşılmayan parça öğe olmaz', () {
      const entry = CapturedEntry(type: CaptureType.unknown, raw: 'şey');
      expect(narrativeItemFromCapture(entry, today), isNull);
    });

    test('L3 düşük güveni korunur', () {
      const entry = CapturedEntry(
        type: CaptureType.expense,
        raw: 'kahve 25',
        amount: 25,
        unit: 'tl',
        confident: false,
      );
      final it = narrativeItemFromCapture(entry, today)!;
      expect(it.kind, 'expense');
      expect(it.unit, 'money');
      expect(it.isLowConfidence, isTrue);
    });

    test('kesirli mood L3 sözleşmesiyle aynı şekilde reddedilir', () {
      const entry = CapturedEntry(
        type: CaptureType.mood,
        raw: 'mood 3.5',
        amount: 3.5,
      );
      expect(narrativeItemFromCapture(entry, today), isNull);
    });
  });
}

void _gatewayTextTests() {
  test('F1.2: gateway metni tarih ve para birimini açıkça yazar', () {
    final text = narrativeGatewayText(
      narrative: '  kahve 45, 7 saat uyudum ',
      today: DateTime(2026, 11, 1, 23, 59),
      currencyCode: 'try',
    );
    expect(
      text,
      'Local reference date: 2026-11-01\nCurrency: TRY\n\n'
      'kahve 45, 7 saat uyudum',
    );
  });
}
