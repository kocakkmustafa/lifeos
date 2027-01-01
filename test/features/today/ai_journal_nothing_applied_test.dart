// L2-061 r2 point 14: the journal screen's "nothing was written" path keeps a
// test of its own. An answer the person approved (all fields sourced) whose
// write still yields no row is a failure: the text stays, no green tick.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/presentation/screens/ai_journal_entry_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

String _ymd(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

class _WaterParse extends AiParseService {
  const _WaterParse();
  @override
  Future<AiParseResult> parse(AiInput input) async => AiParseResult(
    confidence: .9,
    actions: [
      AiAction(
        type: 'health_log',
        date: _ymd(DateTime.now()),
        data: const {'water_ml': 500},
      ),
    ],
  );
}

/// The real bridge's check passes, but the store writes nothing.
class _NothingWritten implements AiEntryApplyService {
  final savable = <bool>[];
  @override
  Future<int> apply(
    AiParseResult result, {
    required AiAnswerSource source,
    void Function()? checkCurrent,
    String? photoText,
    void Function()? onPhotoTextNotKept,
  }) async {
    final v = source.check(result);
    savable.addAll([for (final (i, _) in result.actions.indexed) v.canSave(i)]);
    return 0;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The person did not agree to save the health value (they were told).
class _Refused extends _NothingWritten {
  @override
  Future<int> apply(
    AiParseResult result, {
    required AiAnswerSource source,
    void Function()? checkCurrent,
    String? photoText,
    void Function()? onPhotoTextNotKept,
  }) async => throw const HealthValueNotAllowed();
}

class _Premium extends PremiumService {
  const _Premium();
  @override
  bool hasAccess(PremiumFeature feature) => true;
}

void main() {
  for (final refused in [false, true]) {
    testWidgets(
      refused
          ? 'a health value the person did not agree to save is '
                'no failure: the text stays'
          : 'an approved answer that writes nothing is not a success',
      (tester) async {
        final apply = refused ? _Refused() : _NothingWritten();
        final container = ProviderContainer(
          overrides: [
            aiParseServiceProvider.overrideWithValue(const _WaterParse()),
            aiEntryApplyServiceProvider.overrideWithValue(apply),
            premiumServiceProvider.overrideWithValue(const _Premium()),
            aiAvailableProvider.overrideWith((ref) async => true),
            currencyCodeProvider.overrideWith((ref) async => 'USD'),
            currencySymbolProvider.overrideWith((ref) async => r'$'),
          ],
        );
        addTearDown(container.dispose);
        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: buildAppTheme(),
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const AiJournalEntryScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final labels = AppLocalizations.of(
          tester.element(find.byType(AiJournalEntryScreen)),
        )!;
        const input = 'drank 500 ml water';
        await tester.enterText(find.byType(TextField), input);
        await tester.tap(find.text(labels.aiJournalSubmitButton));
        await tester.pumpAndSettle();
        // Every field has a source: the sheet lets the person approve.
        await tester.tap(find.text(labels.aiConfirmApplyActions(1)));
        await tester.pumpAndSettle();
        expect(apply.savable, [if (!refused) true]);
        expect(
          find.text('⚠️ ${labels.aiJournalNothingApplied}'),
          refused ? findsNothing : findsOneWidget,
        );
        expect(find.textContaining('❌'), findsNothing);
        expect(find.text(input), findsOneWidget, reason: 'the text stays');
        expect(find.textContaining('✅'), findsNothing);
      },
    );
  }
}
