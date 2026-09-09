import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/config/ai_config.dart';
import 'package:lifeos/core/services/ai_routine_suggester.dart';

const _local = RoutineSuggestion(
  headline: 'Local fixture',
  suggestedTime: '07:30',
);

class _Fallback implements AiRoutineSuggester {
  final calls = <({String name, String module, String? frequency})>[];

  @override
  RoutineSuggestion? suggest({
    required String name,
    required String moduleType,
    String? frequencyType,
  }) {
    calls.add((name: name, module: moduleType, frequency: frequencyType));
    return _local;
  }
}

Future<void> _drain() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

http.Response _success(String headline) => http.Response(
  jsonEncode({
    'candidates': [
      {
        'content': {
          'parts': [
            {
              'text': jsonEncode({
                'headline': headline,
                'rationale': 'Offline response fixture',
                'suggestedTime': '12:34',
              }),
            },
          ],
        },
      },
    ],
  }),
  200,
);

void main() {
  test('configuration requires both explicit cloud enablement and a key', () {
    expect(
      AiConfig.isConfigured,
      AiConfig.cloudAiEnabled && AiConfig.apiKey.isNotEmpty,
    );
  });

  test('provider selection obeys the complete cloud policy', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final service = container.read(aiRoutineSuggesterProvider);
    expect(
      service,
      AiConfig.isConfigured
          ? isA<GeminiRoutineSuggester>()
          : isA<RuleBasedRoutineSuggester>(),
    );
    // The provider is inspected only; enabled tests never call its real client.
  });

  test('direct instance rejects thin input without HTTP or fallback', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      return _success('Must not be requested');
    });
    addTearDown(client.close);
    final fallback = _Fallback();
    final service = GeminiRoutineSuggester(client: client, fallback: fallback);
    for (final name in ['', 'ab', '  a  ']) {
      expect(service.suggest(name: name, moduleType: 'health'), isNull);
    }
    await _drain();
    expect(requests, isEmpty);
    expect(fallback.calls, isEmpty);
  });

  if (!AiConfig.isConfigured) {
    test(
      'direct instance sends zero requests and preserves fallback args',
      () async {
        final requests = <http.Request>[];
        final client = MockClient((request) async {
          requests.add(request);
          return _success('Cloud fixture must stay unreachable');
        });
        addTearDown(client.close);
        final fallback = _Fallback();
        final service = GeminiRoutineSuggester(
          client: client,
          fallback: fallback,
        );
        for (final input in [
          (name: '  Journal  ', module: 'life', frequency: 'weekly'),
          (name: 'Stored routine', module: 'health', frequency: 'daily'),
        ]) {
          expect(
            service.suggest(
              name: input.name,
              moduleType: input.module,
              frequencyType: input.frequency,
            ),
            same(_local),
          );
          await _drain();
          expect(
            requests,
            isEmpty,
            reason: 'Disabled cloud must not build an HTTP request',
          );
          expect(fallback.calls.last, input);
        }
      },
    );
  } else {
    test(
      'enabled fake HTTP preserves sync fallback, dedup and cache',
      () async {
        final requests = <http.Request>[];
        final pending = <Completer<http.Response>>[];
        final client = MockClient((request) {
          requests.add(request);
          final response = Completer<http.Response>();
          pending.add(response);
          return response.future;
        });
        addTearDown(client.close);
        final fallback = _Fallback();
        final service = GeminiRoutineSuggester(
          client: client,
          fallback: fallback,
        );
        expect(
          service.suggest(
            name: ' Journal ',
            moduleType: 'life',
            frequencyType: 'weekly',
          ),
          same(_local),
        );
        await _drain();
        expect(requests, hasLength(1));
        expect(fallback.calls.single, (
          name: ' Journal ',
          module: 'life',
          frequency: 'weekly',
        ));
        expect(
          service.suggest(name: 'JOURNAL', moduleType: 'life'),
          same(_local),
        );
        await _drain();
        expect(requests, hasLength(1));
        expect(requests.single.url.host, 'generativelanguage.googleapis.com');
        expect(requests.single.url.queryParameters, isNot(contains('key')));
        expect(requests.single.headers['x-goog-api-key'], AiConfig.apiKey);
        expect(requests.single.body, contains(' Journal '));
        expect(requests.single.body, contains('Domain: life'));
        pending.single.complete(_success('Cached fixture'));
        await _drain();
        final cached = service.suggest(name: 'journal', moduleType: 'life')!;
        expect(cached.headline, 'Cached fixture');
        expect(cached.rationale, 'Offline response fixture');
        expect(cached.suggestedTime, '12:34');
        expect(cached.kind, isNull);
        expect(requests, hasLength(1));
        expect(
          service.suggest(name: 'journal', moduleType: 'education'),
          same(_local),
        );
        await _drain();
        expect(requests, hasLength(2));
        pending.last.complete(_success('Second domain fixture'));
        await _drain();
      },
    );

    test('enabled fake failure leaves fallback and permits retry', () async {
      var requests = 0;
      final client = MockClient((_) async {
        requests++;
        return http.Response('Offline failure fixture', 500);
      });
      addTearDown(client.close);
      final fallback = _Fallback();
      final service = GeminiRoutineSuggester(
        client: client,
        fallback: fallback,
      );
      for (var attempt = 1; attempt <= 2; attempt++) {
        expect(
          service.suggest(name: 'journal', moduleType: 'life'),
          same(_local),
        );
        await _drain();
        expect(requests, attempt);
      }
    });
  }
}
