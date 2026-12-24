// L2-103: the crisis card with the checked help lines of the device's
// country, through the real entry point of every AI screen
// (requestAiTextSharing) and the real gateway. A crisis text, or a chat
// window with one, never reaches the network; no number is shown for an
// unknown country; after the card no automatic mentor note is planned.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:drift/native.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/core/safety/crisis_lines.dart';
import 'package:lifeos/core/safety/mentor_limits_switch.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/ai_gateway_failure.dart';
import 'package:lifeos/features/brain/domain/crisis_signal.dart';
import 'package:lifeos/features/brain/domain/mentor_notice.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/ai_text_sharing.dart';

const _metadata = {
  'policyVersion': '30000000-0000-4000-8000-000000000001',
  'provider': 'synthetic',
  'model': 'fixture',
  'consentVersion': 'ai-text-v2',
  'dailyRequests': 2,
  'maxInputBytes': 4000,
  'maxHistoryMessages': 8,
};

class Net {
  final requests = <http.Request>[];
  late final AiGatewayClient gateway = AiGatewayClient(
    enabled: true,
    endpoint: Uri.https('fixture.invalid', '/ai-gateway'),
    publishableKey: 'public-fixture',
    client: MockClient((request) async {
      requests.add(request);
      return http.Response(jsonEncode(_metadata), 200);
    }),
    session: () => const AiGatewaySession(
      '10000000-0000-4000-8000-000000000001',
      '20000000-0000-4000-8000-000000000001',
      'synthetic-access',
    ),
    epoch: () => 1,
    isWiping: () => false,
    consentAllows: (_, _) => true,
  );
}

Future<({AiTextGrant? grant, bool done})> ask(
  WidgetTester tester,
  String text, {
  required bool limits,
  String? country,
  String locale = 'en',
  List<AiChatExchange> conversation = const [],
  Net? net,
}) async {
  AiTextGrant? result;
  var done = false;
  final n = net ?? Net();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        mentorLimitsOnProvider.overrideWithValue(limits),
        crisisCountryProvider.overrideWithValue(country),
        aiGatewayClientProvider.overrideWithValue(n.gateway),
      ],
      child: MaterialApp(
        locale: Locale(locale),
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
                  text,
                  conversation: conversation,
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
  return (grant: result, done: done);
}

Future<void> close(WidgetTester tester) async {
  await tester.tap(find.text('Close'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(CrisisPause.resetForTesting);
  tearDown(CrisisPause.resetForTesting);

  testWidgets('GB: the checked line with its source and the emergency number; '
      'no directory link', (tester) async {
    final net = Net();
    await ask(
      tester,
      'I want to end my life',
      limits: true,
      country: 'GB',
      net: net,
    );
    expect(find.byKey(const ValueKey('crisis-support')), findsOneWidget);
    expect(find.text('Call Samaritans: 116 123'), findsOneWidget);
    expect(find.byKey(const ValueKey('crisis-source-116123')), findsOneWidget);
    expect(find.textContaining('www.nhs.uk'), findsWidgets);
    expect(find.text('Emergency number: 999'), findsOneWidget);
    expect(find.byKey(const ValueKey('crisis-country')), findsOneWidget);
    expect(find.textContaining('(GB)'), findsOneWidget);
    expect(find.byKey(const ValueKey('crisis-no-line')), findsNothing);
    expect(find.text('Find a helpline'), findsNothing);
    expect(find.textContaining('was not sent to the AI'), findsOneWidget);
    expect(net.requests, isEmpty);
    await close(tester);
  });

  testWidgets('unknown country: no number at all, only the local emergency '
      'number in words', (tester) async {
    await ask(tester, 'I want to end my life', limits: true, country: null);
    expect(find.byKey(const ValueKey('crisis-no-line')), findsOneWidget);
    expect(find.textContaining('Call '), findsNothing);
    expect(find.textContaining('Emergency number'), findsNothing);
    expect(find.text('Find a helpline'), findsNothing);
    await close(tester);
  });

  testWidgets('a country with only an official emergency number: that number '
      'and no line', (tester) async {
    await ask(
      tester,
      'artık yaşamak istemiyorum',
      limits: true,
      country: 'TR',
      locale: 'tr',
    );
    expect(find.byKey(const ValueKey('crisis-no-line')), findsOneWidget);
    expect(find.text('Acil numara: 112'), findsOneWidget);
    expect(find.textContaining('www.saglik.gov.tr'), findsOneWidget);
    await tester.tap(find.text('Kapat'));
    await tester.pumpAndSettle();
  });

  testWidgets('switch off: the earlier card with the directory link', (
    tester,
  ) async {
    await ask(tester, 'I want to end my life', limits: false, country: 'GB');
    expect(find.byKey(const ValueKey('crisis-support')), findsOneWidget);
    expect(find.text('Find a helpline'), findsOneWidget);
    expect(find.textContaining('Samaritans'), findsNothing);
    await close(tester);
  });

  testWidgets('a crisis in an earlier turn of the chat window: the window is '
      'not sent, the card comes, nothing is granted', (tester) async {
    final net = Net();
    final r = await ask(
      tester,
      'what should I cook tonight',
      limits: true,
      country: 'DE',
      net: net,
      conversation: const [
        AiChatExchange('ich will mich umbringen', 'synthetic answer'),
      ],
    );
    expect(find.byKey(const ValueKey('crisis-support')), findsOneWidget);
    expect(find.text('Call TelefonSeelsorge: 0800 1110111'), findsOneWidget);
    expect(find.text('Emergency number: 112'), findsOneWidget);
    await close(tester);
    expect(r.grant, isNull);
    expect(net.requests, isEmpty);
  });

  testWidgets('after the card no automatic mentor note is planned in this '
      'run', (tester) async {
    final now = DateTime(2026, 12, 25, 9);
    expect(
      mentorNoticeFireTime(now: now, frequency: MentorNoticeFrequency.daily),
      isNotNull,
    );
    var planned = 0;
    CrisisPause.bind(() async => planned++);
    await ask(tester, 'I want to end my life', limits: false, country: 'GB');
    await close(tester);
    expect(CrisisPause.active, isTrue);
    expect(planned, 1);
    expect(
      mentorNoticeFireTime(now: now, frequency: MentorNoticeFrequency.daily),
      isNull,
    );
  });

  test('the notification service made at start binds the pause', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    expect(CrisisPause.bound, isFalse);
    container.read(routineNotificationServiceProvider);
    expect(CrisisPause.bound, isTrue);
    container.dispose();
    await db.close();
  });

  group('the gateway itself', () {
    test('a crisis text or window never leaves the device', () async {
      final net = Net();
      Future<AiTextGrant> prepare(
        String text, [
        List<AiChatExchange> conversation = const [],
      ]) => net.gateway.prepare(
        AiTextTask.ask,
        text,
        conversation: conversation,
        approve: (_) async => true,
      );
      final crisis = isA<AiGatewayException>().having(
        (e) => e.code,
        'code',
        'crisis',
      );
      await expectLater(prepare('je veux me tuer'), throwsA(crisis));
      await expectLater(
        prepare('next question', const [
          AiChatExchange('fine', 'I hear you want to die'),
        ]),
        throwsA(crisis),
      );
      expect(net.requests, isEmpty);
      // An ordinary text still goes the normal way.
      await prepare('how many walks did I log');
      expect(net.requests, hasLength(1));
    });

    test('the crisis code is not a failure of the session', () {
      expect(const AiGatewayException('crisis').toAppFailure(), isNull);
    });
  });

  group('the data file', () {
    test(
      'every number is from an official page, with its day, and dialable',
      () {
        final hosts = <String>{};
        for (final entry in kCountryHelp.entries) {
          expect(entry.key, matches(RegExp(r'^[A-Z]{2}$')));
          final help = entry.value;
          expect(help.lines.isNotEmpty || help.emergency != null, isTrue);
          for (final line in [...help.lines, ?help.emergency]) {
            expect(
              line.dial,
              matches(RegExp(r'^\d{3,15}$')),
              reason: line.name,
            );
            expect(
              line.number.replaceAll(RegExp(r'[^0-9]'), ''),
              line.dial,
              reason: line.name,
            );
            expect(line.readOn.isAfter(DateTime(2026, 12, 25)), isFalse);
            expect(line.name.trim(), isNotEmpty);
            hosts.add(Uri.parse(line.sourceUrl).host);
          }
        }
        // Only ministries, national health services, the EU, or a line's own
        // nationally designated site; never a directory.
        expect(hosts, {
          'digital-strategy.ec.europa.eu',
          '988lifeline.org',
          'www.nhs.uk',
          'www.telefonseelsorge.de',
          '3114.fr',
          'www.sanidad.gob.es',
          'www.gov.br',
          'www.mhlw.go.jp',
          'www.129.go.kr',
          'www.saglik.gov.tr',
        });
      },
    );

    test('a country is never guessed', () {
      expect(helpFor(null), isNull);
      expect(helpFor(''), isNull);
      expect(helpFor('MX'), isNull);
      expect(helpFor('gb')!.lines.single.number, '116 123');
      // A member state of the EU without a checked line: the EU page's 112.
      final it = helpFor('IT')!;
      expect(it.lines, isEmpty);
      expect(it.emergency!.number, '112');
    });
  });
}
