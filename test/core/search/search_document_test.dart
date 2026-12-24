// L2-092: one search document per record, with its area and its owner.
// While an area is off nothing of its record becomes a document.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/search/search_document.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _h = SearchSensitive.health;
const _f = SearchSensitive.finance;
const _r = SearchSensitive.relationships;
const _all = SearchSensitive.all;

RecordRow record(
  String kind,
  Map<String, Object?> payload, {
  String id = 'r1',
  String owner = 'acct:a',
  int version = 2,
  bool deleted = false,
  String day = '2026-12-20',
  String? rawPayload,
}) => RecordRow(
  id: id,
  ownerRef: owner,
  sourceRef: 'new/$id',
  kind: kind,
  kindVersion: version,
  occurredAt: 0,
  recordedAt: 0,
  localDay: day,
  utcOffsetMinutes: 180,
  source: 'test',
  revision: 1,
  deleted: deleted,
  payload: rawPayload ?? jsonEncode(payload),
);

void main() {
  group('area permission', () {
    test('a category nobody answered counts as off', () async {
      SharedPreferences.setMockInitialValues({});
      expect(SearchAreas.enabledMask(await SharedPreferences.getInstance()), 0);
    });

    test('only a category switched on counts; off stays off', () async {
      SharedPreferences.setMockInitialValues({
        MemoryCategoryPreferences.key('health'): true,
        MemoryCategoryPreferences.key('finance'): false,
      });
      expect(
        SearchAreas.enabledMask(await SharedPreferences.getInstance()),
        _h,
      );
      SharedPreferences.setMockInitialValues({
        for (final c in MemoryCategoryPreferences.categories)
          MemoryCategoryPreferences.key(c): true,
      });
      expect(
        SearchAreas.enabledMask(await SharedPreferences.getInstance()),
        _all,
      );
    });

    test('the areas are the categories of the memory, no second list', () {
      expect(
        SearchAreas.bits.keys.toSet(),
        MemoryCategoryPreferences.categories.toSet(),
      );
      expect(SearchAreas.bits.keys.toSet(), MemorySensitive.all.toSet());
    });
  });

  group('area of a record', () {
    final movement = record('movement', {
      'amountMinor': 4500,
      'currency': 'TRY',
      'direction': 'out',
      'category': 'Eczane',
    });
    final measurement = record('measurement', {
      'metric': 'tansiyon',
      'unit': 'mmHg',
      'value': 120,
    });

    test('money is finance, a measurement is health', () {
      expect(buildSearchDocument(movement, _f)!.sensitive, _f);
      expect(buildSearchDocument(measurement, _h)!.sensitive, _h);
      expect(buildSearchDocument(measurement, _h)!.body, contains('tansiyon'));
      expect(buildSearchDocument(measurement, _h)!.body, contains('120'));
    });

    test('while its area is off a record has no document at all', () {
      expect(buildSearchDocument(movement, 0), isNull);
      expect(buildSearchDocument(movement, _h | _r), isNull);
      expect(buildSearchDocument(measurement, _f | _r), isNull);
    });

    test('an asset and money fields of an event or a plan are finance', () {
      final asset = record('asset', {
        'assetClass': 'physical',
        'name': 'Araba',
      });
      final service = record('event', {'title': 'Servis', 'assetId': 'a1'});
      final budget = record('intent', {'title': 'Market', 'monthlyLimit': 900});
      for (final r in [asset, service, budget]) {
        expect(buildSearchDocument(r, _f)!.sensitive, _f, reason: r.kind);
        expect(buildSearchDocument(r, _h | _r), isNull, reason: r.kind);
      }
    });

    test('a plan of the health module is health', () {
      final plan = record('intent', {'title': 'Su iç', 'moduleType': 'health'});
      expect(buildSearchDocument(plan, _h)!.sensitive, _h);
      expect(buildSearchDocument(plan, _f | _r), isNull);
    });

    test('a study record is in no sensitive area', () {
      final study = record('event', {'title': 'Fizik', 'courseId': 'c1'});
      expect(buildSearchDocument(study, 0)!.sensitive, 0);
      expect(buildSearchDocument(study, 0)!.body, 'Fizik');
    });

    test('an unclear record is sensitive in every area', () {
      // A title alone says nothing about its area: it may be a doctor's
      // appointment, a debt or a person.
      final event = record('event', {'title': 'Işıl ile kontrol'});
      final plan = record('intent', {'title': 'Borcu öde', 'status': 'open'});
      for (final r in [event, plan]) {
        expect(buildSearchDocument(r, _h | _f), isNull, reason: r.kind);
        expect(buildSearchDocument(r, _h | _r), isNull, reason: r.kind);
        expect(buildSearchDocument(r, _f | _r), isNull, reason: r.kind);
        expect(buildSearchDocument(r, _all)!.sensitive, _all, reason: r.kind);
      }
    });

    test('free text enters only while every area is on, with every bit', () {
      final withNote = record('movement', {
        'amountMinor': 4500,
        'currency': 'TRY',
        'direction': 'out',
        'note': 'Işıl için ilaç',
      });
      final financeOnly = buildSearchDocument(withNote, _f)!;
      expect(financeOnly.body, isNot(contains('ilaç')));
      expect(financeOnly.sensitive, _f);
      final everything = buildSearchDocument(withNote, _all)!;
      expect(everything.body, contains('Işıl için ilaç'));
      expect(everything.sensitive, _all);
    });

    test('a memory is free text: only with every area on', () {
      final memory = record('memory', {
        'text': 'Işıl doğum günü',
        'relatedIds': ['00000000-0000-4000-8000-000000000001'],
      }, version: 1);
      expect(buildSearchDocument(memory, _h | _f), isNull);
      expect(buildSearchDocument(memory, _r), isNull);
      expect(buildSearchDocument(memory, _all)!.body, 'Işıl doğum günü');
    });

    test('raw input and derived statements never become a document', () {
      final raw = record('capture_input', {
        'rawText': 'Işıl',
        'channel': 'chat',
      }, version: 1);
      final derived = record('inference', {
        'statement': 'Işıl uyku',
        'confidence': 0.9,
        'basisIds': <String>[],
      }, version: 1);
      expect(buildSearchDocument(raw, _all), isNull);
      expect(buildSearchDocument(derived, _all), isNull);
      // Also when such a record carries a label the other kinds show.
      final labelled = record('capture_input', {
        'rawText': 'Işıl',
        'channel': 'chat',
        'title': 'Işıl',
      }, version: 1);
      expect(buildSearchDocument(labelled, _all), isNull);
    });

    test('deleted, unclaimed, unknown or broken records have none', () {
      final fields = {'title': 'Fizik', 'courseId': 'c1'};
      expect(buildSearchDocument(record('event', fields), 0), isNotNull);
      expect(
        buildSearchDocument(record('event', fields, deleted: true), _all),
        isNull,
      );
      expect(
        buildSearchDocument(record('event', fields, owner: ''), _all),
        isNull,
      );
      expect(
        buildSearchDocument(record('event', fields, version: 9), _all),
        isNull,
      );
      expect(
        buildSearchDocument(record('nothing', fields, version: 1), _all),
        isNull,
      );
      expect(
        buildSearchDocument(record('event', {}, rawPayload: '{'), _all),
        isNull,
      );
      expect(
        buildSearchDocument(record('event', {}, rawPayload: '[1]'), _all),
        isNull,
      );
      expect(
        buildSearchDocument(record('event', fields, day: '20261220'), _all),
        isNull,
      );
    });

    test('the document carries the record id, owner and day', () {
      final doc = buildSearchDocument(
        record('event', {'title': 'Fizik', 'courseId': 'c1'}, id: 'x9'),
        0,
      )!;
      expect(doc.ref, 'x9');
      expect(doc.owner, 'acct:a');
      expect(doc.day, 20261220);
      expect(doc.kind, 'event');
      expect(doc.folded, 'fizik');
    });

    test('whole numbers have no fraction, others keep theirs', () {
      final doc = buildSearchDocument(
        record('measurement', {'metric': 'kilo', 'unit': 'kg', 'value': 72.5}),
        _h,
      )!;
      expect(doc.body, 'kilo kg 72.5');
      final whole = buildSearchDocument(
        record('measurement', {'metric': 'su', 'unit': 'ml', 'value': 500.0}),
        _h,
      )!;
      expect(whole.body, 'su ml 500');
    });
  });
}
