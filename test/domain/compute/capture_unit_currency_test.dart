import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';

class _Sinks implements QuickCaptureSinks {
  @override
  Future<void> addExpense(double amount, String? note, DateTime date) async {
    await addFinance('expense', amount, note, date);
    await brainIngest(CaptureType.expense, amount, date);
  }

  final calls = <String>[];
  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? note,
    DateTime day,
  ) async => calls.add('$type:$amount');
  @override
  Future<void> addHealthEntry(
    String type,
    double amount,
    String? unit,
    DateTime day,
  ) async => calls.add('$type:$amount:$unit');
  @override
  Future<void> setMood(int mood, DateTime day) async => calls.add('mood:$mood');
  @override
  Future<void> brainIngest(
    CaptureType type,
    double amount,
    DateTime day,
  ) async => calls.add('brain:${type.name}:$amount');
}

void main() {
  test('unsupported and conflicting water units never become measurements', () {
    for (final raw in [
      'water 12 oz',
      'su 12 ons',
      'water 12oz',
      'water 2 gallons',
      'su 2 şişe',
      'water 500 ml oz',
      'water 2 litre ml',
      'water 1l 250ml',
      'water 12 mystery',
    ]) {
      final entry = parseQuickCapture(raw).single;
      expect(entry.type, CaptureType.unknown, reason: raw);
      expect(entry.raw, raw);
    }
  });

  test(
    'water normalization overflow/underflow is unknown with zero sinks',
    () async {
      final hugeFinite = '9${List.filled(307, '0').join()}';
      expect(
        double.parse(hugeFinite).isFinite,
        isTrue,
        reason:
            'The litre/glass defect is scaling overflow, not parse overflow',
      );
      final rawInputs = [
        'water ${hugeFinite}l',
        'su $hugeFinite litre',
        'water $hugeFinite glasses',
        'su $hugeFinite bardak',
        'water ${hugeFinite}0 ml',
        'water 0.${List.filled(400, '0').join()}1 litre',
      ];
      final sinks = _Sinks();
      final service = QuickCaptureApplyService(sinks);
      for (final raw in rawInputs) {
        final parsed = parseQuickCapture(raw);
        expect(parsed.single.type, CaptureType.unknown, reason: raw);
        expect(parsed.single.amount, isNull, reason: raw);
        expect(await service.apply(parsed, DateTime(2026, 7, 19)), 0);
        expect(sinks.calls, isEmpty);
      }
    },
  );

  test('TR/EN water defaults and recognized units retain exact quantities', () {
    for (final sample in <String, double>{
      'su 500': 500,
      '2 su': 500,
      'water 1.5l': 1500,
      'su 1,5 litre': 1500,
      '500ml su': 500,
      '3 bardak su': 750,
      '2 glasses of water': 500,
      'I drank 500 ml water today': 500,
      'bugün 500 ml su içtim': 500,
    }.entries) {
      final entry = parseQuickCapture(sample.key).single;
      expect(entry.type, CaptureType.water, reason: sample.key);
      expect(entry.amount, sample.value, reason: sample.key);
      expect(entry.unit, 'ml');
    }
  });

  test(
    'explicit finance identity matches codes and aliases, never symbols alone',
    () {
      for (final sample in <String, String>{
        'coffee 10 USD': 'USD',
        r'coffee 10$': 'USD',
        'income 10 eur': 'EUR',
        'salary 10€': 'EUR',
        'kahve 10 TL': 'TRY',
        'maaş 10 lira': 'TRY',
        'coffee 10 try': 'TRY',
        'kahve 10₺': 'TRY',
      }.entries) {
        final entry = parseQuickCapture(sample.key).single;
        expect(captureNeedsCurrencyContext(entry), isTrue);
        expect(captureCurrencyMatches(entry, sample.value), isTrue);
        expect(
          captureCurrencyMatches(entry, sample.value.toLowerCase()),
          isTrue,
        );
        // L2-059: a bare "\$" is the dollar of a dollar profile; GBP never.
        expect(captureCurrencyMatches(entry, 'GBP'), isFalse);
        expect(
          captureCurrencyMatches(entry, 'CAD'),
          sample.key.contains(r'$'),
        );
        expect(captureCurrencyMatches(entry, null), isFalse);
      }
      for (final raw in [
        'coffee 10 USD EUR',
        'income 10€ USD',
        'kahve 10₺ USD',
        // YENİ-70a: JPY artık tanınır; çelişen iki birim yine anlaşılmadı.
        'income 500 JPY TL',
        'coffee 10 USD GBP',
      ]) {
        expect(parseQuickCapture(raw).single.type, CaptureType.unknown);
      }
      // L2-059: GBP and the listed dollars are read with their own code.
      for (final (raw, code) in [
        ('coffee 10 GBP', 'GBP'),
        (r'coffee 10 C$', 'CAD'),
        ('income 10£', 'GBP'),
      ]) {
        final entry = parseQuickCapture(raw).single;
        expect(captureCurrencyMatches(entry, code), isTrue, reason: raw);
        expect(captureCurrencyMatches(entry, 'USD'), isFalse, reason: raw);
      }
      for (final raw in ['coffee 45', 'income 500', 'maaş 500']) {
        final entry = parseQuickCapture(raw).single;
        expect(captureNeedsCurrencyContext(entry), isFalse);
        expect(captureCurrencyMatches(entry, 'EUR'), isTrue);
      }
    },
  );

  test(
    'direct apply rejects missing/mismatched explicit context before sinks',
    () async {
      final day = DateTime(2026, 7, 19);
      final sinks = _Sinks();
      final service = QuickCaptureApplyService(sinks);
      final entry = parseQuickCapture('coffee 10 USD').single;
      expect(await service.apply([entry], day), 0);
      expect(await service.apply([entry], day, currencyCode: 'EUR'), 0);
      expect(sinks.calls, isEmpty);
      expect(await service.apply([entry], day, currencyCode: 'USD'), 1);
      expect(sinks.calls, ['expense:10.0', 'brain:expense:10.0']);
      sinks.calls.clear();
      expect(await service.apply(parseQuickCapture('water 12 oz'), day), 0);
      expect(sinks.calls, isEmpty);
      expect(
        await service.apply(
          parseQuickCapture('income 7; water 500ml'),
          day,
          currencyCode: 'EUR',
        ),
        2,
      );
      expect(sinks.calls, [
        'income:7.0',
        'hydration_ml:500.0:ml',
        'brain:water:500.0',
      ]);
    },
  );
}
