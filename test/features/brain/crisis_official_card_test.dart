// L2-103: the crisis card with the checked help lines of the device's
// country, through the real entry point of every AI screen
// (requestAiTextSharing) and the real gateway. A crisis text, or a chat
// window with one, never reaches the network; no number is shown for an
// unknown country; after the card no automatic mentor note is planned.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:lifeos/core/safety/device_country.dart';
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
  Map<String, Object?>? where,
  bool channelFails = false,
  bool noChannel = false,
  Locale? phoneLocale,
  String locale = 'en',
  List<AiChatExchange> conversation = const [],
  Net? net,
}) async {
  AiTextGrant? result;
  var done = false;
  final n = net ?? Net();
  // The real country source over its channel: [country] is what the mobile
  // network says, [where] the whole answer of the phone.
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    kDeviceCountryChannel,
    noChannel
        ? null
        : (call) async {
            if (channelFails) throw PlatformException(code: 'failed');
            expect(call.method, 'where');
            return where ?? {'network': country?.toLowerCase()};
          },
  );
  addTearDown(
    () => messenger.setMockMethodCallHandler(kDeviceCountryChannel, null),
  );
  if (phoneLocale != null) {
    tester.platformDispatcher.localeTestValue = phoneLocale;
    tester.platformDispatcher.localesTestValue = [phoneLocale];
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        mentorLimitsOnProvider.overrideWithValue(limits),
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
  if (noChannel) {
    // Nothing on the other side answers: the card waits at most its second.
    expect(find.byKey(const ValueKey('crisis-support')), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }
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
    // L2-103: the country's name in the app's language, never its code.
    expect(find.textContaining('(United Kingdom)'), findsOneWidget);
    expect(find.textContaining('(GB)'), findsNothing);
    expect(find.byKey(const ValueKey('crisis-no-line')), findsNothing);
    expect(find.text('Find a helpline'), findsNothing);
    expect(find.textContaining('was not sent to the AI'), findsOneWidget);
    expect(net.requests, isEmpty);
    await close(tester);
  });

  testWidgets('the country is named in the app\'s language (Turkish app, '
      'phone in Germany)', (tester) async {
    await ask(
      tester,
      'I want to end my life',
      limits: true,
      country: 'DE',
      locale: 'tr',
    );
    expect(find.byKey(const ValueKey('crisis-country')), findsOneWidget);
    expect(find.textContaining('(Almanya)'), findsOneWidget);
    expect(find.textContaining('(DE)'), findsNothing);
    await tester.tap(find.text('Kapat'));
    await tester.pumpAndSettle();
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

  group('the country is where the phone is, never its language', () {
    Future<void> expectNoNumber(WidgetTester tester) async {
      expect(find.byKey(const ValueKey('crisis-no-line')), findsOneWidget);
      expect(find.byKey(const ValueKey('crisis-country')), findsNothing);
      expect(find.textContaining('Call '), findsNothing);
      expect(find.textContaining('Emergency number'), findsNothing);
      expect(find.textContaining('988'), findsNothing);
      expect(find.text('Find a helpline'), findsNothing);
      await close(tester);
    }

    testWidgets('an English (US) phone in Istanbul, by its time zone: 112, '
        'never 988', (tester) async {
      await ask(
        tester,
        'I want to end my life',
        limits: true,
        phoneLocale: const Locale('en', 'US'),
        where: const {'network': null, 'zone': 'Europe/Istanbul'},
      );
      expect(find.text('Emergency number: 112'), findsOneWidget);
      expect(find.textContaining('www.saglik.gov.tr'), findsOneWidget);
      expect(find.textContaining('(Türkiye)'), findsOneWidget);
      expect(find.textContaining('988'), findsNothing);
      await close(tester);
    });

    testWidgets('an English (US) phone on a Turkish network in a US time '
        'zone: the network wins, 112', (tester) async {
      await ask(
        tester,
        'I want to end my life',
        limits: true,
        phoneLocale: const Locale('en', 'US'),
        where: const {'network': 'tr', 'zone': 'America/New_York'},
      );
      expect(find.text('Emergency number: 112'), findsOneWidget);
      expect(find.textContaining('988'), findsNothing);
      await close(tester);
    });

    testWidgets('a Turkish phone in New York: 988', (tester) async {
      await ask(
        tester,
        'artık yaşamak istemiyorum',
        limits: true,
        locale: 'tr',
        phoneLocale: const Locale('tr', 'TR'),
        where: const {'zone': 'America/New_York'},
      );
      expect(find.byKey(const ValueKey('crisis-line-988')), findsOneWidget);
      expect(find.textContaining('(Amerika Birleşik Devletleri)'), findsOneWidget);
      expect(find.textContaining('112'), findsNothing);
      await tester.tap(find.text('Kapat'));
      await tester.pumpAndSettle();
    });

    testWidgets('unknown: no network, a zone of no single country', (
      tester,
    ) async {
      await ask(
        tester,
        'I want to end my life',
        limits: true,
        phoneLocale: const Locale('en', 'US'),
        where: const {'network': '', 'zone': 'Etc/UTC'},
      );
      await expectNoNumber(tester);
    });

    testWidgets('a failing channel: no number', (tester) async {
      await ask(
        tester,
        'I want to end my life',
        limits: true,
        phoneLocale: const Locale('en', 'US'),
        channelFails: true,
      );
      await expectNoNumber(tester);
    });

    testWidgets('a missing channel: no number', (tester) async {
      await ask(
        tester,
        'I want to end my life',
        limits: true,
        phoneLocale: const Locale('en', 'US'),
        noChannel: true,
      );
      await expectNoNumber(tester);
    });

    test('the zone table: one country per zone, only checked countries, '
        'no shared or disputed zone', () {
      final zone = RegExp(r'^[A-Za-z_-]+(/[A-Za-z_-]+){0,2}$');
      for (final e in kZoneCountry.entries) {
        expect(e.key, matches(zone));
        expect(e.value, matches(RegExp(r'^[A-Z]{2}$')));
        expect(kCountryHelp.containsKey(e.value), isTrue, reason: e.key);
      }
      // Cyprus has no zone of its own that is clear for the country alone;
      // it is known by its mobile network.
      for (final c in kCountryHelp.keys.where((c) => c != 'CY')) {
        expect(kZoneCountry.containsValue(c), isTrue, reason: c);
      }
      expect(kZoneCountry.containsValue('CY'), isFalse);
      for (final z in const [
        'Asia/Famagusta',
        'Asia/Nicosia',
        'Europe/Busingen',
        'Etc/UTC',
        'UTC',
        'GMT',
        'GB-Eire',
        'Europe/Kyiv',
        'America/Mexico_City',
      ]) {
        expect(countryOfZone(z), isNull, reason: z);
      }
      expect(countryOfZone(' Europe/Istanbul '), 'TR');
      expect(countryOfZone(null), isNull);
      expect(countryOfZone(3), isNull);
    });

    test('the network country: two letters or nothing', () {
      expect(countryOfNetwork('tr'), 'TR');
      expect(countryOfNetwork(' us '), 'US');
      expect(countryOfNetwork(''), isNull);
      expect(countryOfNetwork('--'), isNull);
      expect(countryOfNetwork('usa'), isNull);
      expect(countryOfNetwork(null), isNull);
    });

    test(
      'no answer from the phone in time, or an empty answer: unknown',
      () async {
        const channel = MethodChannel('lifeos.device.country.slow');
        final messenger = TestWidgetsFlutterBinding.ensureInitialized()
            .defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(
          channel,
          (_) => Completer<Object?>().future,
        );
        expect(
          await readDeviceCountry(
            channel: channel,
            timeout: const Duration(milliseconds: 10),
          ),
          isNull,
        );
        messenger.setMockMethodCallHandler(channel, (_) async => null);
        expect(await readDeviceCountry(channel: channel), isNull);
        messenger.setMockMethodCallHandler(channel, null);
      },
    );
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
