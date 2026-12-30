// The review sheet names the day a row is saved on. A row without a date is
// saved on the day of the card's clock, so the sheet shows that day too, also
// when it is drawn again after midnight.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/presentation/widgets/ai_confirmation_sheet.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  // A day that is never the wall clock's day while the test runs.
  final cardClock = DateTime(2025, 3, 14, 23, 58);

  Widget app(Widget child) => MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  testWidgets('a row without a date shows the day it is saved on', (t) async {
    await t.pumpWidget(
      app(
        AiConfirmationSheet(
          result: const AiParseResult(
            confidence: .9,
            actions: [
              AiAction(type: 'health_log', date: '', data: {'water_ml': 500}),
            ],
          ),
          source: AiAnswerSource(
            text: 'I drank 500 ml water',
            reference: cardClock,
            now: cardClock,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();

    final day = DateFormat.yMMMEd('en').format(cardClock);
    expect(find.textContaining(day), findsOne);
  });

  testWidgets('the asked day of a row without a date is that day too', (
    t,
  ) async {
    late String value;
    await t.pumpWidget(
      app(
        Builder(
          builder: (context) {
            value = aiSourceValue(
              context,
              const AiAction(type: 'health_log', date: '', data: {}),
              const SourceGap(0, SourceField.day, 'date'),
              day: cardClock,
            );
            return const SizedBox();
          },
        ),
      ),
    );
    await t.pumpAndSettle();

    expect(value, DateFormat.yMMMEd('en').format(cardClock));
  });

  testWidgets('the sheet asks to confirm the day the row is saved on', (
    t,
  ) async {
    await t.pumpWidget(
      app(
        AiConfirmationSheet(
          result: const AiParseResult(
            confidence: .9,
            actions: [
              AiAction(type: 'health_log', date: '', data: {'water_ml': 500}),
            ],
          ),
          source: AiAnswerSource(
            text: 'yesterday I drank 500 ml water',
            reference: cardClock,
            now: cardClock,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(
      find.text(
        l10n.aiSourceConfirm(
          l10n.aiSourceFieldDay,
          DateFormat.yMMMEd('en').format(cardClock),
        ),
      ),
      findsOne,
    );
  });
}
