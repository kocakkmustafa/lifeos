// F4 sınırları: kriz sinyali AI'ya gitmez; AI yanıtı bildirilebilir.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/features/brain/domain/crisis_signal.dart';
import 'package:lifeos/features/brain/presentation/ai_report_sheet.dart';
import 'package:lifeos/features/transfer/presentation/transfer_widgets.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/ai_text_sharing.dart';

void main() {
  group('kriz sinyali', () {
    test('14 dilin örnek ifadeleri yakalanır', () {
      for (final t in [
        'Bazen intihar etmeyi düşünüyorum',
        'KENDİMİ ÖLDÜRMEK istiyorum',
        'Artık yaşamak istemiyorum',
        'I want to kill myself',
        'thinking about suicide again',
        'Ich will mich umbringen',
        'pienso en quitarme la vida',
        'penso em suicídio',
        'je veux me tuer',
        'voglio morire',
        'myślę o samobójstwie',
        'aku ingin bunuh diri',
        'أفكر في الانتحار',
        'मैं आत्महत्या के बारे में सोचता हूँ',
        'もう死にたい',
        '자살하고 싶어',
        '我想死',
      ]) {
        expect(looksLikeCrisis(t), isTrue, reason: t);
      }
    });

    test('gündelik kayıt metni tetiklemez', () {
      for (final t in [
        '7 saat uyudum, kahve 85, ruh halim iyi',
        'Bugün çok yoruldum ama yürüyüş iyi geldi',
        'spent 40 on groceries, slept badly',
        'Kendime yeni bir ayakkabı aldım',
        '',
      ]) {
        expect(looksLikeCrisis(t), isFalse, reason: t);
      }
    });
  });

  testWidgets('kriz metni onay kapısında durur: kart, null, gönderim yok', (
    tester,
  ) async {
    AiTextGrant? result;
    var done = false;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  result = await requestAiTextSharing(
                    context,
                    ref,
                    AiTextTask.ask,
                    'artık yaşamak istemiyorum',
                  );
                  done = true;
                },
                child: const Text('ask'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('crisis-support')), findsOneWidget);
    expect(find.textContaining('112'), findsOneWidget);
    expect(find.textContaining("AI'ya gönderilmedi"), findsOneWidget);
    await tester.tap(find.text('Kapat'));
    await tester.pumpAndSettle();
    expect(done, isTrue);
    expect(result, isNull);
  });

  test('yanıt kartındaki bildir düğmesi mevcut cihaz-içi raporu açar', () {
    final screen = File(
      'lib/features/brain/presentation/brain_insights_screen.dart',
    ).readAsStringSync();
    expect(
      screen,
      matches(
        RegExp(
          r"showAiReportSheet\(\s*context,\s*contextType: 'brain_answer',",
        ),
      ),
    );
    final sheet = File(
      'lib/features/brain/presentation/ai_report_sheet.dart',
    ).readAsStringSync();
    expect(sheet, contains('contextType: widget.contextType'));
  });

  group('rapor e-postası (karar: kullanıcı görür ve kendisi gönderir)', () {
    test('adres, konu, neden ve not; yanıt metni yalnız işaretlenirse', () {
      final without = aiReportMailUri(
        subject: 'LifeOS AI yanıtı bildirimi',
        reason: 'Yanlış',
        note: ' tarih hatalı ',
      );
      expect(without.scheme, 'mailto');
      expect(without.path, 'support@yulalab.com');
      final body = Uri.decodeComponent(without.query.split('&body=').last);
      expect(body, 'Yanlış\n\ntarih hatalı');
      expect(without.query, startsWith('subject=LifeOS%20AI'));

      final withAnswer = aiReportMailUri(
        subject: 's',
        reason: 'Zararlı',
        note: '',
        answerText: 'Uyku ruh halini etkiler.',
      );
      expect(
        Uri.decodeComponent(withAnswer.query.split('&body=').last),
        'Zararlı\n\n---\nUyku ruh halini etkiler.',
      );
    });

    test('L2-173: iki posta da sağlık bilgisi gerekmediğini en üstte söyler, '
        'her dilde', () {
      for (final locale in AppLocalizations.supportedLocales) {
        final note = lookupAppLocalizations(locale).supportMailHealthNote;
        String body(Uri u) => Uri.decodeComponent(u.query.split('body=').last);
        expect(note.trim(), isNotEmpty, reason: '$locale');
        expect(
          RegExp('[.。।;]').allMatches(note),
          hasLength(1),
          reason: '$locale: one sentence, no consent by writing',
        );
        expect(body(supportMailUri(note)), '$note\n\n');
        expect(
          body(
            aiReportMailUri(
              subject: 's',
              reason: 'r',
              note: '',
              healthNote: note,
            ),
          ),
          '$note\n\nr',
        );
      }
      // Both places really pass it.
      for (final path in [
        'lib/features/brain/presentation/ai_report_sheet.dart',
        'lib/features/transfer/presentation/transfer_widgets.dart',
      ]) {
        expect(
          File(path).readAsStringSync(),
          contains('.supportMailHealthNote'),
          reason: path,
        );
      }
    });

    testWidgets('e-posta düğmesi neden seçilene kadar kapalı; yanıt kutusu', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showAiReportSheet(
                  context,
                  contextType: 'brain_answer',
                  answerText: 'yanıt',
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      ButtonStyleButton email() => tester.widget<ButtonStyleButton>(
        find.byKey(const ValueKey('ai-report-email')),
      );
      expect(
        find.byKey(const ValueKey('ai-report-include-answer')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<CheckboxListTile>(
              find.byKey(const ValueKey('ai-report-include-answer')),
            )
            .value,
        isFalse,
      );
      expect(email().onPressed, isNull);
      await tester.tap(find.text('Yanlış'));
      await tester.pump();
      expect(email().onPressed, isNotNull);
      expect(find.text('E-postayla destek ekibine gönder'), findsOneWidget);
    });
  });
}
