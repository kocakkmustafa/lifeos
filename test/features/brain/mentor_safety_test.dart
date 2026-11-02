// F4 sınırları: kriz sinyali AI'ya gitmez; AI yanıtı bildirilebilir.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/features/brain/domain/crisis_signal.dart';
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
      contains("showAiReportSheet(context, contextType: 'brain_answer')"),
    );
    final sheet = File(
      'lib/features/brain/presentation/ai_report_sheet.dart',
    ).readAsStringSync();
    expect(sheet, contains('contextType: widget.contextType'));
  });
}
