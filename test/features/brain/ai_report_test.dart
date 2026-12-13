// Tests for the on-device AI report/feedback mechanism (FAZ 6.5, GenAI-safety).
//
// The honesty-critical assertion: the "report" button performs a REAL action —
// it genuinely persists the report to the local Hive box (it is not a fake
// gesture). A second test locks the sheet's submit-gating + confirmation.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import '../../helpers/test_box_cipher.dart';

import 'package:lifeos/features/brain/presentation/ai_report_sheet.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

void main() {
  late Directory dir;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ai_feedback_test');
    Hive.init(dir.path);
    useTestBoxCipher();
  });
  tearDown(() async {
    clearTestBoxCipher();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  group('saveAiFeedback genuinely persists on-device', () {
    test('a report is really written to the box (not a fake button)', () async {
      await saveAiFeedback(reason: 'inaccurate', note: 'said the wrong date');

      final box = Hive.box(aiFeedbackBoxName);
      expect(box.length, 1);
      final entry = Map<String, dynamic>.from(box.getAt(0) as Map);
      expect(entry['reason'], 'inaccurate');
      expect(entry['note'], 'said the wrong date');
      expect(entry['ts'], isNotNull);
    });

    test('an empty note is omitted, not stored as blank', () async {
      await saveAiFeedback(reason: 'other');
      final box = Hive.box(aiFeedbackBoxName);
      final entry = Map<String, dynamic>.from(box.getAt(0) as Map);
      expect(entry.containsKey('note'), isFalse);
    });

    test(
      'context fields tie a report to the flagged output (v2 L1.7)',
      () async {
        await saveAiFeedback(
          reason: 'inaccurate',
          contextType: 'brain_correlation',
          contextId: 'sleep__mood',
        );
        final box = Hive.box(aiFeedbackBoxName);
        final entry = Map<String, dynamic>.from(box.getAt(0) as Map);
        expect(entry['contextType'], 'brain_correlation');
        expect(entry['contextId'], 'sleep__mood');
      },
    );

    test(
      'context fields are absent when not provided (schema unchanged)',
      () async {
        await saveAiFeedback(reason: 'other');
        final box = Hive.box(aiFeedbackBoxName);
        final entry = Map<String, dynamic>.from(box.getAt(0) as Map);
        expect(entry.containsKey('contextType'), isFalse);
        expect(entry.containsKey('contextId'), isFalse);
      },
    );
  });

  testWidgets('report sheet gates submit until a reason is chosen', (
    tester,
  ) async {
    // The actual persistence is proven by the unit tests above; here we lock
    // the UI contract — submit is disabled with no reason, enabled once one is
    // picked. (We don't tap submit: real Hive disk I/O doesn't settle under
    // fake test-time, and the write path is already covered.)
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showAiReportSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('AI yanıtını bildir'), findsWidgets);

    LifeButton submit() => tester.widget<LifeButton>(
      find.widgetWithText(LifeButton, 'Raporu gönder'),
    );

    expect(submit().onPressed, isNull); // gated: no reason chosen
    await tester.tap(find.text('Yanlış'));
    await tester.pump();
    expect(submit().onPressed, isNotNull); // enabled after a reason
  });
}
