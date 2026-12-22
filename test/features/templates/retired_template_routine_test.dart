import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/templates/data/template_registry.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

const _retiredIds = [
  'longevity',
  'sleep',
  'immunity',
  'pms_calcium',
  'menstrual_iron',
  'period_ginger',
  'period_zinc',
  'probiotic_gut_brain',
  'period_omega3',
  'period_heat_therapy',
  'perimenopause_cbti',
  'pms_aerobic',
];

/// The 'period_ginger' template as it was written before L2-197-R1.
const _oldGinger = PresetTemplate(
  id: 'period_ginger',
  title: 'Dismenore için Zencefil',
  subtitle: 'İlk 3-4 gün · 750-2000 mg',
  description: 'Eski açıklama',
  rationale: 'Eski gerekçe: 750-2000 mg/gün',
  icon: Icons.medication_outlined,
  domain: TemplateDomain.supplement,
  duration: 'Adetin ilk 3-4 günü',
  metadata: {'phase': 'menstrual', 'dose': '750-2000mg'},
);

void main() {
  test('retired templates leave the list but their ids still resolve', () {
    expect(TemplateRegistry.retired.map((t) => t.id), _retiredIds);
    final listed = TemplateRegistry.all.map((t) => t.id).toList();
    expect(listed.toSet(), hasLength(listed.length));
    for (final id in _retiredIds) {
      expect(listed, isNot(contains(id)));
      expect(TemplateRegistry.byId(id)?.id, id);
      expect(TemplateRegistry.isRetired(id), isTrue);
    }
    expect(TemplateRegistry.isRetired('magnesium'), isFalse);
    expect(TemplateRegistry.byId('unknown'), isNull);
    // The settings row promises "60+" templates.
    expect(TemplateRegistry.all.length, greaterThanOrEqualTo(60));
  });

  test('a routine made from an old template stays exactly as it was', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = RoutineRepository(db);
    final id = await repository.createFromTemplate(_oldGinger);
    final before = (await db.select(db.routines).get()).single;

    // What the app does with templates afterwards does not touch the row.
    await ProgramsRepository(db).seedDefaultsIfEmpty();
    final current = TemplateRegistry.byId('period_ginger')!;
    expect(await repository.ensureFromTemplate(current), isFalse);

    final after = (await db.select(db.routines).get()).single;
    expect(after, before);
    expect(after.id, id);
    expect(after.name, 'Dismenore için Zencefil');
    expect(after.frequency, 'Adetin ilk 3-4 günü');
    final source =
        (jsonDecode(after.metadataJson) as Map)['templateSource'] as Map;
    expect(source['templateId'], 'period_ginger');
    expect(source['templateRationale'], 'Eski gerekçe: 750-2000 mg/gün');
    expect(source['dose'], '750-2000mg');
  });

  test('a program day never turns a retired template into a routine', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final programs = ProgramsRepository(db);
    await programs.seedDefaultsIfEmpty();
    await db.customStatement(
      'UPDATE program_days SET suggested_template_ids = ? '
      "WHERE program_id = 'seed.habit-formation-66' AND day_number = 1",
      [
        jsonEncode(['period_ginger', 'tiny_habits']),
      ],
    );
    final created = await programs.activateSuggestedTemplates(
      programId: 'seed.habit-formation-66',
      dayNumber: 1,
      routineRepository: RoutineRepository(db),
    );
    expect(created, 1);
    final routine = (await db.select(db.routines).get()).single;
    expect(routine.metadataJson, contains('tiny_habits'));
  });
}
