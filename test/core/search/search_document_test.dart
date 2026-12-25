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
      final asset = record('asset', {'assetClass': 'physical'});
      final service = record('event', {
        'assetId': 'a1',
        'maintenanceType': 'oil',
      });
      final budget = record('intent', {'monthlyLimit': 900, 'currency': 'TRY'});
      for (final r in [asset, service, budget]) {
        expect(buildSearchDocument(r, _f)!.sensitive, _f, reason: r.kind);
        expect(buildSearchDocument(r, _h | _r), isNull, reason: r.kind);
      }
    });

    test('a plan of the health module is health', () {
      final plan = record('intent', {
        'moduleType': 'health',
        'frequency': 'daily',
      });
      expect(buildSearchDocument(plan, _h)!.sensitive, _h);
      expect(buildSearchDocument(plan, _f | _r), isNull);
    });

    test('a health plan with a cost is health and finance', () {
      final plan = record('intent', {
        'moduleType': 'health',
        'frequency': 'monthly',
        'targetAmount': 500,
      });
      expect(buildSearchDocument(plan, _h | _f)!.sensitive, _h | _f);
      expect(buildSearchDocument(plan, _h), isNull);
      expect(buildSearchDocument(plan, _f), isNull);
      final unclear = record('intent', {'targetAmount': 500});
      expect(buildSearchDocument(unclear, _f)!.sensitive, _f);
    });

    test('names the person typed (title, name, category, make, model) need '
        'every area, except the title of a study record', () {
      final typed = [
        record('movement', {
          'amountMinor': 4500,
          'currency': 'TRY',
          'category': 'Eczane',
        }),
        record('asset', {'assetClass': 'physical', 'name': 'Araba'}),
        record('asset', {'assetClass': 'physical', 'make': 'Marka'}),
        record('asset', {'assetClass': 'physical', 'model': 'Model'}),
        record('event', {'title': 'Servis', 'assetId': 'a1'}),
        record('intent', {'title': 'Su iç', 'moduleType': 'health'}),
        record('measurement', {'metric': 'kilo', 'name': 'Sabah', 'value': 7}),
      ];
      for (final r in typed) {
        expect(buildSearchDocument(r, _h | _f), isNull, reason: r.payload);
        expect(
          buildSearchDocument(r, _all)!.sensitive,
          _all,
          reason: r.payload,
        );
      }
      final course = record('intent', {
        'title': 'Fizik',
        'moduleType': 'education',
      });
      expect(buildSearchDocument(course, 0)!.body, 'Fizik');
      // Any other typed name of a study record is free text.
      for (final extra in const ['category', 'name', 'make', 'model']) {
        final named = record('intent', {
          'title': 'Kurs',
          'moduleType': 'education',
          extra: 'Tedavi',
        });
        expect(buildSearchDocument(named, _h | _f), isNull, reason: extra);
        expect(buildSearchDocument(named, _all)!.sensitive, _all);
      }
      // Two module fields that differ say nothing: unclear.
      final mixed = record('intent', {
        'title': 'Kurs',
        'moduleType': 'education',
        'linkedModule': 'health',
      });
      expect(buildSearchDocument(mixed, _h | _f), isNull);
      expect(buildSearchDocument(mixed, _all)!.sensitive, _all);
      // A study record with money is finance, and its title then free text.
      final fee = record('event', {
        'title': 'Kurs ücreti',
        'courseId': 'c1',
        'amount': 300,
      });
      expect(buildSearchDocument(fee, _f), isNull);
      expect(buildSearchDocument(fee, _all)!.sensitive, _all);
    });

    test('a study record is in no sensitive area', () {
      final study = record('event', {'title': 'Fizik', 'courseId': 'c1'});
      expect(buildSearchDocument(study, 0)!.sensitive, 0);
      expect(buildSearchDocument(study, 0)!.body, 'Fizik');
    });

    test('an unclear record is sensitive in every area', () {
      // A title alone says nothing about its area: it may be a doctor's
      // appointment, a debt or a person.
      final event = record('event', {'title': 'Işıkgöl ile kontrol'});
      final plan = record('intent', {'title': 'Borcu öde', 'status': 'open'});
      // Also without any typed name: chosen values alone say no area.
      final bare = record('intent', {'status': 'open', 'frequency': 'daily'});
      for (final r in [event, plan, bare]) {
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
        'note': 'Işıkgöl için ilaç',
      });
      final financeOnly = buildSearchDocument(withNote, _f)!;
      expect(financeOnly.body, isNot(contains('ilaç')));
      expect(financeOnly.sensitive, _f);
      final everything = buildSearchDocument(withNote, _all)!;
      expect(everything.body, contains('Işıkgöl için ilaç'));
      expect(everything.sensitive, _all);
    });

    test('a memory is free text: only with every area on', () {
      final memory = record('memory', {
        'text': 'Işıkgöl doğum günü',
        'relatedIds': ['00000000-0000-4000-8000-000000000001'],
      }, version: 1);
      expect(buildSearchDocument(memory, _h | _f), isNull);
      expect(buildSearchDocument(memory, _r), isNull);
      expect(buildSearchDocument(memory, _all)!.body, 'Işıkgöl doğum günü');
    });

    test('raw input and derived statements never become a document', () {
      final raw = record('capture_input', {
        'rawText': 'Işıkgöl',
        'channel': 'chat',
      }, version: 1);
      final derived = record('inference', {
        'statement': 'Işıkgöl uyku',
        'confidence': 0.9,
        'basisIds': <String>[],
      }, version: 1);
      expect(buildSearchDocument(raw, _all), isNull);
      expect(buildSearchDocument(derived, _all), isNull);
      // Also when such a record carries a label the other kinds show.
      final labelled = record('capture_input', {
        'rawText': 'Işıkgöl',
        'channel': 'chat',
        'title': 'Işıkgöl',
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
      for (final day in [
        '20261220',
        '+026-12-20',
        '2026-12-2x',
        '٢٠٢٦-12-20',
      ]) {
        expect(
          buildSearchDocument(record('event', fields, day: day), _all),
          isNull,
          reason: day,
        );
      }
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

    test(
      'the parts name the field of every word, in the order of the body',
      () {
        final doc = buildSearchDocument(
          record('measurement', {
            'metric': 'kilo',
            'unit': 'kg',
            'value': 72.5,
            'note': 'after the run',
          }),
          _all,
        )!;
        expect(doc.parts, [
          (field: 'metric', value: 'kilo'),
          (field: 'unit', value: 'kg'),
          (field: 'value', value: '72.5'),
          (field: 'note', value: 'after the run'),
        ]);
        expect(doc.body, [for (final p in doc.parts) p.value].join(' '));
      },
    );
  });
}
