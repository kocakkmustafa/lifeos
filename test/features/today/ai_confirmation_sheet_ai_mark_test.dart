// L2-177 — the AI journal's review sheet marks what the online AI made.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/presentation/widgets/ai_confirmation_sheet.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  testWidgets('the review sheet carries the AI mark', (t) async {
    final at = DateTime(2026, 11, 18, 9);
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: AiConfirmationSheet(
              result: const AiParseResult(
                confidence: .9,
                actions: [
                  AiAction(
                    type: 'health_log',
                    date: '2026-11-18',
                    data: {'type': 'health_log', 'water_ml': 500},
                  ),
                ],
              ),
              source: AiAnswerSource(
                text: 'I drank 500 ml water',
                reference: at,
                now: at,
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-made-tag')), findsOne);
    expect(find.text('Made by AI'), findsOne);
  });
}
