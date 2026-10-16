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
  });
  String? failure;
  final ready = Completer<void>();
  @override
  Future<AiTextGrant> prepare(
    AiTextTask task,
    String text, {
    required Future<bool> Function(AiTextDisclosure) approve,
  }) async {
    try {
      return await super.prepare(
        task,
        text,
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

void main() {
  for (final consent in [false, true]) {
    testWidgets(
      'journal consent $consent and quota failure retain text and existing local data',
      (tester) async {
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
        // Widget fake time must not wait on MockClient's request-body drain.
        // Wire-body serialization is independently covered by ai_gateway_test.
        final client = MockClient.streaming((r, _) async {
          final code = r.method == 'GET' ? 200 : 429;
          final body = r.method == 'GET'
              ? jsonEncode({
                  'policyVersion': '30000000-0000-4000-8000-000000000001',
                  'provider': 'synthetic',
                  'model': 'fixture',
                  'consentVersion': 'ai-text-v1',
                  'dailyRequests': 2,
                  'maxInputBytes': 1000,
                })
              : 'private upstream details must not appear';
          if (r.method == 'POST') posts++;
          return http.StreamedResponse(Stream.value(utf8.encode(body)), code);
        });
        addTearDown(client.close);
        final epoch = Object();
        final gateway = _ObservedGateway(
          enabled: true,
          endpoint: Uri.https('fixture.invalid', '/gateway'),
          publishableKey: 'public-fixture',
          client: client,
          session: () => const AiGatewaySession('u', 's', 'synthetic-token'),
          epoch: () => epoch,
          isWiping: () => false,
        );
        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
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
        expect(find.textContaining('synthetic (fixture)'), findsOneWidget);
        await tester.tap(
          find.text(consent ? labels.aiShareSend : labels.brainSettingsCancel),
        );
        await tester.pumpAndSettle();
        expect(posts, consent ? 1 : 0);
        final controller = tester
            .widget<TextField>(find.byType(TextField))
            .controller!;
        expect(controller.text, text);
        final health = await db.select(db.healthDailyLogs).getSingle();
        expect(
          (
            health.id,
            health.caloriesConsumed,
            health.waterMl,
            health.sleepHours,
          ),
          ('manual', 1800, 1500, 7),
        );
        expect(await db.select(db.financeTransactions).get(), isEmpty);
        expect(await db.select(db.studyDailyLogs).get(), isEmpty);
        expect(find.textContaining('private upstream details'), findsNothing);
        if (consent) expect(find.text(labels.aiGatewayLimit), findsOneWidget);
      },
    );
  }
}
