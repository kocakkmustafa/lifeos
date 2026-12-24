import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/today/presentation/screens/ai_journal_entry_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _Premium extends PremiumService {
  const _Premium();
  @override
  bool hasAccess(PremiumFeature feature) => true;
}

class _ObservedGateway extends AiGatewayClient {
  _ObservedGateway({
    required super.enabled,
    required super.endpoint,
    required super.publishableKey,
    required super.client,
    required super.session,
    required super.epoch,
    required super.isWiping,
    required super.consentAllows,
  });
  String? failure;
  final ready = Completer<void>();
  @override
  Future<AiTextGrant> prepare(
    AiTextTask task,
    String text, {
    required Future<bool> Function(AiTextDisclosure) approve,
    List<AiChatExchange> conversation = const [],
    bool temporary = false,
  }) async {
    try {
      return await super.prepare(
        task,
        text,
        conversation: conversation,
        temporary: temporary,
        approve: (d) {
          if (!ready.isCompleted) ready.complete();
          return approve(d);
        },
      );
    } on AiGatewayException catch (e) {
      failure = e.code;
      if (!ready.isCompleted) ready.complete();
      rethrow;
    }
  }
}

void main() => registerAiJournalGatewayTests();

void registerAiJournalGatewayTests({
  Future<void> Function(WidgetTester tester, String name)? onEvidence,
  bool useSyntheticViewport = true,
}) {
  for (final scenario in [
    'decline',
    'limit',
    'review_required',
    'request_not_retryable',
    'offline',
    'late_owner_change',
  ]) {
    final consent = scenario != 'decline';
    testWidgets('journal $scenario retains text and existing local data', (
      tester,
    ) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final at = DateTime(2026, 10, 16);
      await db
          .into(db.healthDailyLogs)
          .insert(
            HealthDailyLogsCompanion.insert(
              id: 'manual',
              date: '2026-10-16',
              caloriesConsumed: 1800,
              protein: 80,
              carbs: 200,
              fats: 60,
              waterMl: 1500,
              sleepHours: 7,
              workoutCompleted: true,
              cardioMinutes: 30,
              stretchCompleted: true,
              createdAt: at,
              updatedAt: at,
            ),
          );
      var posts = 0;
      final lateResponse = Completer<http.StreamedResponse>();
      // Widget fake time must not wait on MockClient's request-body drain.
      // Wire-body serialization is independently covered by ai_gateway_test.
      final client = MockClient.streaming((r, _) async {
        if (r.method == 'POST' && scenario == 'late_owner_change') {
          posts++;
          return lateResponse.future;
        }
        if (r.method == 'POST' && scenario == 'offline') {
          posts++;
          throw http.ClientException('offline fixture');
        }
        final code = r.method == 'GET'
            ? 200
            : scenario == 'limit'
            ? 429
            : 409;
        final body = r.method == 'GET'
            ? jsonEncode({
                'policyVersion': '30000000-0000-4000-8000-000000000001',
                'provider': 'synthetic',
                'model': 'fixture',
                'consentVersion': 'ai-text-v2',
                'dailyRequests': 2,
                'maxInputBytes': 1000,
              })
            : jsonEncode({
                'error': scenario,
                'private': 'private upstream details must not appear',
              });
        if (r.method == 'POST') posts++;
        return http.StreamedResponse(Stream.value(utf8.encode(body)), code);
      });
      addTearDown(client.close);
      var epoch = Object();
      final gateway = _ObservedGateway(
        enabled: true,
        endpoint: Uri.https('fixture.invalid', '/gateway'),
        publishableKey: 'public-fixture',
        client: client,
        session: () => const AiGatewaySession('u', 's', 'synthetic-token'),
        epoch: () => epoch,
        isWiping: () => false,
        consentAllows: (_, _) => true,
      );
      if (useSyntheticViewport) {
        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
      }
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            premiumServiceProvider.overrideWithValue(const _Premium()),
            aiGatewayClientProvider.overrideWithValue(gateway),
          ],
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
      const text = 'Synthetic journal input';
      await tester.enterText(find.byType(TextField), text);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.tap(find.text(labels.aiJournalSubmitButton));
      for (var i = 0; i < 20 && !gateway.ready.isCompleted; i++) {
        await tester.pump();
        await tester.runAsync(() async {});
      }
      await tester.pumpAndSettle();
      expect(
        find.text(labels.aiShareTitle),
        findsOneWidget,
        reason: 'gateway=${gateway.failure}',
      );
      expect(posts, 0);
      expect(find.textContaining('synthetic, model fixture'), findsOneWidget);
      if (onEvidence != null) await onEvidence(tester, 'consent_$scenario');
      await tester.tap(
        find.text(consent ? labels.aiShareSend : labels.brainSettingsCancel),
      );
      if (scenario != 'late_owner_change') {
        for (var i = 0; i < 20; i++) {
          await tester.pump();
          await tester.runAsync(() async {});
        }
        await tester.pumpAndSettle();
      }
      if (scenario == 'late_owner_change') {
        for (var i = 0; i < 20 && posts == 0; i++) {
          await tester.pump();
          await tester.runAsync(() async {});
        }
        expect(posts, 1);
        epoch = Object();
        // A late billable response after reset must not write local records.
        lateResponse.complete(
          http.StreamedResponse(
            Stream.value(
              utf8.encode(
                jsonEncode({
                  'id': 'late-obsolete-result',
                  'result': [
                    {
                      'type': 'health_log',
                      'date': '2026-10-16',
                      'water_ml': 9999,
                    },
                  ],
                }),
              ),
            ),
            200,
          ),
        );
        for (var i = 0; i < 20; i++) {
          await tester.pump();
          await tester.runAsync(() async {});
        }
        await tester.pumpAndSettle();
      }
      expect(posts, consent ? 1 : 0);
      final controller = tester
          .widget<TextField>(find.byType(TextField))
          .controller!;
      expect(controller.text, text);
      final health = await db.select(db.healthDailyLogs).getSingle();
      expect(
        (health.id, health.caloriesConsumed, health.waterMl, health.sleepHours),
        ('manual', 1800, 1500, 7),
      );
      expect(await db.select(db.financeTransactions).get(), isEmpty);
      expect(await db.select(db.studyDailyLogs).get(), isEmpty);
      expect(find.textContaining('private upstream details'), findsNothing);
      if (consent) {
        final message = switch (scenario) {
          'limit' => labels.aiGatewayLimit,
          'review_required' || 'offline' => labels.aiGatewayReviewRequired,
          'request_not_retryable' => labels.aiGatewayNotRetryable,
          _ => labels.aiGatewayUnavailable,
        };
        expect(find.text(message), findsOneWidget);
        if (onEvidence != null) await onEvidence(tester, 'outcome_$scenario');
      }
    });
  }
}
