// LIFE-UI-06: dürüstlük + tazeleme.
//
// Sohbet Eğitim'de YALNIZ çalışma kaydı (education_log → Drift
// `study_daily_logs`/`courses`) yazar. Bu yüzden:
//  - "Sohbette ekle/düzelt/yanıtla" Eğitim, Rutin, Program ekranlarında yok;
//  - `studyChatAdd` yalnız o Drift deposunu OKUYAN ekranlarda;
//  - sohbet/günlük education_log yazınca ekranlar bayat kalmaz;
//  - bozuk (NaN/∞/negatif/0/aşırı) süre uygulanmaz.
import '../../helpers/ai_answer_confirmed.dart';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/validation/data_validator.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/education_invalidate.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/presentation/widgets/ai_confirmation_sheet.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart' show Locale;

String _read(String p) => File(p).readAsStringSync();

String _today() {
  final n = DateTime.now();
  return '${n.year.toString().padLeft(4, '0')}-'
      '${n.month.toString().padLeft(2, '0')}-'
      '${n.day.toString().padLeft(2, '0')}';
}

AiParseResult _study(Object? minutes, {String course = 'Matematik'}) =>
    AiParseResult(
      confidence: 0.9,
      actions: [
        AiAction(
          type: 'education_log',
          date: _today(),
          data: {
            'type': 'education_log',
            'date': _today(),
            'minutes_studied': minutes,
            'course_name': course,
          },
        ),
      ],
    );

void main() {
  ctaTests();
  late AppDatabase db;
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = ON');
  });
  tearDown(() => db.close());

  test('sohbet çalışma kaydı yazınca Eğitim sağlayıcıları tazelenir', () async {
    final c = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(c.dispose);
    final subs = [
      c.listen(educationRangeStatsProvider, (_, _) {}),
      c.listen(todayStudyLogsProvider, (_, _) {}),
      c.listen(studyHeatmapProvider, (_, _) {}),
      c.listen(coursesListProvider, (_, _) {}),
    ];
    addTearDown(() {
      for (final s in subs) {
        s.close();
      }
    });

    expect((await c.read(educationRangeStatsProvider.future)).totalMinutes, 0);
    expect(await c.read(todayStudyLogsProvider.future), isEmpty);
    expect(await c.read(coursesListProvider.future), isEmpty);

    final applied = await AiEntryApplyService(db).applyConfirmed(_study(50));
    expect(applied, 1);

    // Yardımcı çağrılmadan önce önbellek bayat (neden gerekli olduğu).
    expect(
      (await c.read(educationRangeStatsProvider.future)).totalMinutes,
      0,
      reason: 'invalidate yoksa ekran bayat kalır',
    );

    invalidateEducationProviders(c.invalidate);

    expect((await c.read(educationRangeStatsProvider.future)).totalMinutes, 50);
    final today = await c.read(todayStudyLogsProvider.future);
    expect(today.single.minutesStudied, 50);
    expect((await c.read(studyHeatmapProvider.future))[_today()], 50);
    expect((await c.read(coursesListProvider.future)).single.name, 'Matematik');
  });

  group('bozuk süre uygulanmaz, çökmez', () {
    // L2-061: a value that is not a number at all is no amount, so the
    // source check blocks the row before the store. The promise stays: the
    // person SEES the refusal (a line under the row on the card, which no
    // confirmation lifts), the approve result says nothing was saved (count
    // 0, the chat and journal show that), and nothing is written.
    final en = lookupAppLocalizations(const Locale('en'));
    for (final bad in <Object?>[
      double.nan,
      double.infinity,
      -double.infinity,
      '25',
      null,
    ]) {
      test(
        'minutes_studied=$bad is refused visibly, nothing written',
        () async {
          final result = _study(bad);
          final verdict = confirmedByPerson(result).check(result);
          expect(verdict.canSave(0), isFalse);
          expect(verdict.gapsOf(0).where((g) => g.blocked).map((g) => g.key), [
            'minutes_studied',
          ]);
          expect(
            aiSourceAsks(verdict, 0),
            isEmpty,
            reason: 'nothing to confirm',
          );
          expect(aiSourceNotes(en, verdict, 0), [
            en.aiSourceNotInText(aiSourceFieldLabel(en, SourceField.amount)),
          ]);
          expect(await AiEntryApplyService(db).applyConfirmed(result), 0);
          expect(await db.select(db.studyDailyLogs).get(), isEmpty);
        },
      );
    }

    // A number outside the allowed range has a source once confirmed; the
    // store's validation refuses it loudly.
    for (final bad in <Object?>[-5, 0, 1441, 99999]) {
      test('minutes_studied=$bad', () async {
        // Doğrulama hatası yutulmaz (çağıran onay kartını başarısız gösterir);
        // hiçbir şey yazılmaz.
        await expectLater(
          AiEntryApplyService(db).applyConfirmed(_study(bad)),
          throwsA(isA<ValidationException>()),
        );
        expect(await db.select(db.studyDailyLogs).get(), isEmpty);
      });
    }

    test('25.0 (ondalıklı JSON) tam dakikaya çevrilir ve yazılır', () async {
      final applied = await AiEntryApplyService(
        db,
      ).applyConfirmed(_study(25.0));
      expect(applied, 1);
      expect(
        (await db.select(db.studyDailyLogs).get()).single.minutesStudied,
        25,
      );
    });

    test('1440 dk (bir gün) sınırda kabul edilir', () async {
      expect(await AiEntryApplyService(db).applyConfirmed(_study(1440)), 1);
    });
  });

  // education_log yazan her yol tek yardımcıyla tazeler.
  const writePaths = [
    'lib/features/chat/chat_page.dart',
    'lib/features/today/presentation/screens/ai_journal_entry_screen.dart',
  ];
  for (final f in writePaths) {
    test('$f yazım sonrası invalidateEducationProviders çağırır', () {
      expect(_read(f), contains('invalidateEducationProviders('));
    });
  }

  final uiFiles = [
    ...Directory('lib/features/education').listSync(recursive: true),
    ...Directory('lib/features/routines').listSync(recursive: true),
    ...Directory('lib/features/programs').listSync(recursive: true),
  ].whereType<File>().where((f) => f.path.endsWith('.dart'));

  test('chatAdd/chatFix/chatReply Eğitim, Rutin, Program ekranlarında yok', () {
    final bad = <String>[];
    for (final f in uiFiles) {
      if (RegExp(
        r'\.(chatAdd|chatFix|chatReply)\b',
      ).hasMatch(f.readAsStringSync())) {
        bad.add(f.path);
      }
    }
    expect(bad, isEmpty);
  });

  // "Sohbette çalışma kaydı ekle" yalnız çalışma kaydı deposunu okuyan
  // ekranlarda: kaynak, Drift çalışma sağlayıcılarından birini okumalı.
  const studyReaders = [
    'educationRangeStatsProvider',
    'todayStudyLogsProvider',
    'studyHeatmapProvider',
    'coursesListProvider',
    'weeklyReviewStatsProvider',
    'studyLogServiceProvider',
  ];
  test('studyChatAdd yalnız çalışma kaydı okuyan ekranlarda', () {
    final bad = <String>[];
    for (final f in uiFiles) {
      final src = f.readAsStringSync();
      if (!src.contains('.studyChatAdd')) continue;
      if (!studyReaders.any(src.contains)) bad.add(f.path);
    }
    expect(bad, isEmpty);
  });

  test('Rutin ve Program ekranları studyChatAdd kullanmaz', () {
    final bad = <String>[];
    for (final f in uiFiles.where(
      (f) =>
          f.path.contains('lib/features/routines') ||
          f.path.contains('lib/features/programs'),
    )) {
      if (f.readAsStringSync().contains('.studyChatAdd')) bad.add(f.path);
    }
    expect(bad, isEmpty);
  });
}

// Rutin kurma sohbette yok: kaldırılan rotaya giden CTA'lar geri gelmez.
void ctaTests() {
  test('lib içinde /routines/new çağrısı yok (yalnız yönlendirme tanımı)', () {
    final bad = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path == 'lib/app/router.dart') continue;
      if (f.readAsStringSync().contains("'/routines/new'")) bad.add(f.path);
    }
    expect(bad, isEmpty);
  });
  test('kütüphane FAB ve Beyin "rutine çevir" CTA kalktı', () {
    expect(
      _read('lib/features/templates/screens/template_library_screen.dart'),
      isNot(contains('templatesScratchRoutine')),
    );
    expect(
      _read('lib/features/brain/presentation/brain_insights_screen.dart'),
      isNot(contains('brainInsightActionCta')),
    );
  });
  test('Program ekranı sohbetin yapamadığı işi ima etmez', () {
    final src = _read('lib/shared/design/life_strings_program.dart');
    expect(src, isNot(contains('rutin kurmak')));
    expect(src, isNot(contains('build a lasting routine')));
  });
}
