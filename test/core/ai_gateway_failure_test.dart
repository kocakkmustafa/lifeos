import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_message.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/ai_gateway_failure.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/ai_text_sharing.dart';

const _text = 'Synthetic text, not user data';
const _metadata = {
  'policyVersion': '30000000-0000-4000-8000-000000000001',
  'provider': 'synthetic',
  'model': 'fixture',
  'consentVersion': 'ai-text-v2',
  'dailyRequests': 2,
  'maxInputBytes': 1000,
};

class _Rig {
  _Rig({this.onGet, this.onPost}) {
    transport = MockClient((request) async {
      requests.add(request);
      if (request.method == 'GET') {
        if (onGet != null) return onGet!(request);
        return http.Response(jsonEncode(_metadata), 200);
      }
      return onPost!(request);
    });
    gateway = AiGatewayClient(
      enabled: true,
      endpoint: Uri.https('fixture.invalid', '/ai-gateway'),
      publishableKey: 'public-fixture',
      client: transport,
      session: () => const AiGatewaySession(
        '10000000-0000-4000-8000-000000000001',
        '20000000-0000-4000-8000-000000000001',
        'synthetic-access-token',
      ),
      epoch: () => _epoch,
      isWiping: () => false,
      consentAllows: (_, _) => true,
    );
  }
  static final Object _epoch = Object();
  final Future<http.Response> Function(http.Request)? onGet;
  final Future<http.Response> Function(http.Request)? onPost;
  final requests = <http.Request>[];
  late final MockClient transport;
  late final AiGatewayClient gateway;
  int get posts => requests.where((r) => r.method == 'POST').length;

  Future<AiTextGrant> grant() =>
      gateway.prepare(AiTextTask.ask, _text, approve: (_) async => true);

  Future<AiGatewayException> postError() async {
    final g = await grant();
    try {
      await gateway.execute(g, AiTextTask.ask, _text);
    } on AiGatewayException catch (e) {
      return e;
    }
    fail('expected AiGatewayException');
  }
}

void main() {
  group('status codes map to AppFailure subtypes', () {
    final cases = <(int, String?, Type?)>[
      (429, null, RateLimitedFailure),
      (409, null, ConflictFailure),
      (409, jsonEncode({'error': 'review_required'}), OutcomeUnknownFailure),
      (
        409,
        jsonEncode({'error': 'request_not_retryable'}),
        OutcomeUnknownFailure,
      ),
      (401, null, SessionFailure),
      // Consent / entitlement are not session failures: no AppFailure (null).
      (403, jsonEncode({'error': 'consent_required'}), null),
      (403, jsonEncode({'error': 'entitlement_required'}), null),
      // Non-transport 5xx: no AppFailure; old "text kept" copy (LIFE-177c).
      (503, null, null),
    ];
    for (final (status, body, type) in cases) {
      test('POST $status ${body ?? ''} -> $type, one request', () async {
        final rig = _Rig(
          onPost: (_) async => http.Response(body ?? 'SECRET upstream', status),
        );
        addTearDown(rig.transport.close);
        final e = await rig.postError();
        expect(e.toAppFailure()?.runtimeType, type);
        expect(rig.posts, 1);
      });
    }

    test('403 consent_required keeps its code (LIFE-218 contract)', () async {
      final rig = _Rig(
        onPost: (_) async =>
            http.Response(jsonEncode({'error': 'consent_required'}), 403),
      );
      addTearDown(rig.transport.close);
      final e = await rig.postError();
      expect(e.code, 'consent_required');
    });
  });

  group('transport failures', () {
    test('GET offline -> NetworkUnavailableFailure', () async {
      final rig = _Rig(
        onGet: (_) async => throw http.ClientException('host lookup failed'),
      );
      addTearDown(rig.transport.close);
      try {
        await rig.grant();
        fail('expected throw');
      } on AiGatewayException catch (e) {
        expect(e.code, 'unavailable');
        expect(e.toAppFailure(), isA<NetworkUnavailableFailure>());
      }
    });

    test('GET socket error -> NetworkUnavailableFailure', () async {
      final rig = _Rig(
        onGet: (_) async => throw const SocketException('no route'),
      );
      addTearDown(rig.transport.close);
      try {
        await rig.grant();
        fail('expected throw');
      } on AiGatewayException catch (e) {
        expect(e.toAppFailure(), isA<NetworkUnavailableFailure>());
      }
    });

    test('POST transport error -> OutcomeUnknown, request count 1', () async {
      final rig = _Rig(
        onPost: (_) async => throw http.ClientException('connection reset'),
      );
      addTearDown(rig.transport.close);
      final g = await rig.grant();
      for (var i = 0; i < 2; i++) {
        try {
          await rig.gateway.execute(g, AiTextTask.ask, _text);
          fail('expected throw');
        } on AiGatewayException catch (e) {
          expect(e.toAppFailure(), isA<OutcomeUnknownFailure>());
          expect(e.toAppFailure()!.safeToRetry, isFalse);
        }
      }
      expect(rig.posts, 1);
    });

    test('POST timeout -> OutcomeUnknown, request count 1', () async {
      final rig = _Rig(onPost: (_) async => throw TimeoutException('slow'));
      addTearDown(rig.transport.close);
      final e = await rig.postError();
      expect(e.toAppFailure(), isA<OutcomeUnknownFailure>());
      expect(rig.posts, 1);
    });

    test('POST 200 with unreadable body -> OutcomeUnknown, count 1', () async {
      final rig = _Rig(onPost: (_) async => http.Response('not json', 200));
      addTearDown(rig.transport.close);
      final e = await rig.postError();
      expect(e.toAppFailure(), isA<OutcomeUnknownFailure>());
      expect(rig.posts, 1);
    });

    test('POST 200 with wrong id -> OutcomeUnknown, count 1', () async {
      final rig = _Rig(
        onPost: (_) async =>
            http.Response(jsonEncode({'id': 'other', 'result': 'x'}), 200),
      );
      addTearDown(rig.transport.close);
      final e = await rig.postError();
      expect(e.code, 'unavailable');
      expect(e.toAppFailure(), isA<OutcomeUnknownFailure>());
      expect(rig.posts, 1);
    });
  });

  group('messages (TR/EN) come from the dilim 1 mapper', () {
    for (final lang in ['tr', 'en']) {
      test('every code gives a three-part message, no raw text ($lang)', () {
        final loc = lookupAppLocalizations(Locale(lang));
        const raw = 'RAW_UPSTREAM_9137';
        final errors = [
          const AiGatewayException('limit', cause: raw),
          const AiGatewayException('request_conflict', cause: raw),
          const AiGatewayException(
            'review_required',
            cause: raw,
            outcomeUnknown: true,
          ),
          const AiGatewayException('signed_out', cause: raw),
          AiGatewayException('unavailable', cause: http.ClientException(raw)),
          const AiGatewayException('unavailable', outcomeUnknown: true),
        ];
        for (final e in errors) {
          final text = aiGatewayFailureText(loc, e);
          final m = appFailureMessage(loc, e.toAppFailure()!);
          expect(text, m.toString());
          for (final p in [m.what, m.safe, m.action]) {
            expect(p.trim(), isNotEmpty);
          }
          expect(text, isNot(contains('RAW_UPSTREAM')));
        }
        expect(
          aiGatewayFailureText(loc, const AiGatewayException('limit')),
          appFailureMessage(loc, const RateLimitedFailure()).toString(),
        );
      });
    }

    // LIFE-177g: the gateway's Retry-After must survive the bridge into
    // RateLimitedFailure and reach the chat copy.
    for (final lang in ['tr', 'en']) {
      test('Retry-After reaches RateLimitedFailure and chat text ($lang)', () {
        final loc = lookupAppLocalizations(Locale(lang));
        const wait = Duration(seconds: 30);
        const e = AiGatewayException('limit', retryAfter: wait);
        final f = e.toAppFailure();
        expect(f, isA<RateLimitedFailure>());
        expect((f! as RateLimitedFailure).retryAfter, wait);
        final text = aiGatewayFailureText(loc, e);
        expect(text, contains(loc.appFailureRateLimitedActionAfter(30)));
        expect(
          text,
          isNot(aiGatewayFailureText(loc, const AiGatewayException('limit'))),
        );
      });
    }

    // The server's own 409 says the last result is still open; the chat shows
    // the copy that says when a new request is possible, in every language.
    test(
      'server review_required / request_not_retryable: own copy in chat',
      () {
        for (final locale in AppLocalizations.supportedLocales) {
          final loc = lookupAppLocalizations(locale);
          final general = appFailureMessage(
            loc,
            const OutcomeUnknownFailure(),
          ).toString();
          for (final code in ['review_required', 'request_not_retryable']) {
            final text = aiGatewayFailureText(loc, AiGatewayException(code));
            expect(text, aiGatewayMessage(loc, code), reason: '$locale $code');
            expect(text, isNot(general), reason: '$locale $code');
            expect(text.trim(), isNotEmpty, reason: '$locale $code');
          }
          expect(
            aiGatewayMessage(loc, 'review_required'),
            isNot(aiGatewayMessage(loc, 'unavailable')),
            reason: '$locale has its own text',
          );
          // A broken connection after sending stays "not confirmed".
          expect(
            aiGatewayFailureText(
              loc,
              const AiGatewayException('review_required', outcomeUnknown: true),
            ),
            general,
            reason: '$locale transport',
          );
        }
      },
    );

    test('unknown outcome offers no retry', () {
      expect(
        const AiGatewayException('review_required').toAppFailure()!.safeToRetry,
        isFalse,
      );
    });

    for (final lang in ['tr', 'en']) {
      test('L2-223: stopped on the server has its own quiet copy ($lang)', () {
        final loc = lookupAppLocalizations(Locale(lang));
        const e = AiGatewayException('service_paused');
        expect(e.toAppFailure(), isNull);
        expect(aiGatewayFailureText(loc, e), loc.aiGatewayPaused);
        expect(loc.aiGatewayPaused, isNot(loc.aiGatewayUnavailable));
      });
    }

    for (final lang in ['tr', 'en']) {
      test(
        'consent/account codes keep the old copy, never "session" ($lang)',
        () {
          final loc = lookupAppLocalizations(Locale(lang));
          final session = appFailureMessage(loc, const SessionFailure());
          for (final code in [
            'consent_required',
            'consent_unavailable',
            'consent_off',
            'consent_changed',
            'owner_changed',
            'entitlement_required',
          ]) {
            final e = AiGatewayException(code);
            expect(e.toAppFailure(), isNull, reason: code);
            final text = aiGatewayFailureText(loc, e);
            expect(text, aiGatewayMessage(loc, code), reason: code);
            expect(text, isNot(contains(session.what)), reason: code);
          }
          // A real session error (401) still gets the session message.
          expect(
            aiGatewayFailureText(loc, const AiGatewayException('signed_out')),
            session.toString(),
          );
        },
      );
    }
  });

  group('YENI-46 model_refused / model_output_invalid', () {
    final cases = <(int, String, String)>[
      (422, jsonEncode({'error': 'model_refused'}), 'model_refused'),
      (
        502,
        jsonEncode({'error': 'model_output_invalid'}),
        'model_output_invalid',
      ),
      (502, jsonEncode({'error': 'something_else'}), 'unavailable'),
      (502, '<html>bad gateway SECRET</html>', 'unavailable'),
      (502, '{"error": "model_refused"}', 'unavailable'),
      (422, jsonEncode({'error': 'something_else'}), 'unavailable'),
      (422, jsonEncode({'error': 'model_output_invalid'}), 'unavailable'),
      (422, '{broken', 'unavailable'),
    ];
    for (final (status, body, code) in cases) {
      test('POST $status $body -> $code, known outcome, one request', () async {
        final rig = _Rig(onPost: (_) async => http.Response(body, status));
        addTearDown(rig.transport.close);
        final e = await rig.postError();
        expect(e.code, code);
        expect(e.outcomeUnknown, isFalse);
        expect(rig.posts, 1);
      });
    }

    for (final (lang, refused, invalid) in [
      (
        'tr',
        'AI bu isteği yanıtlamadı. Metniniz korundu. Manuel giriş yapabilirsiniz.',
        "AI'ın yanıtı kullanılamadı. Metniniz korundu. Daha sonra yeniden "
            'deneyebilir veya manuel giriş yapabilirsiniz.',
      ),
      (
        'en',
        'AI did not answer this request. Your text is kept.',
        "The AI's reply could not be used. Your text is kept; you can try again later.",
      ),
    ]) {
      test('mapping and copy ($lang)', () {
        final loc = lookupAppLocalizations(Locale(lang));
        for (final (code, text) in [
          ('model_refused', refused),
          ('model_output_invalid', invalid),
        ]) {
          final e = AiGatewayException(code);
          expect(e.toAppFailure(), isNull, reason: code);
          expect(e.outcomeUnknown, isFalse);
          expect(aiGatewayFailureText(loc, e), text, reason: code);
          expect(aiGatewayMessage(loc, code), text, reason: code);
        }
      });
    }
  });

  test('touched files have no empty catch (slice 1 rule)', () {
    final re = RegExp(r'\bcatch\s*\([^)]*\)\s*\{\s*\}');
    final comments = RegExp(r'//[^\n]*|/\*.*?\*/', dotAll: true);
    for (final path in [
      'lib/core/services/ai_gateway.dart',
      'lib/core/services/ai_gateway_failure.dart',
      'lib/features/chat/chat_page.dart',
      'lib/features/chat/chat_best_effort.dart',
      'lib/shared/widgets/ai_text_sharing.dart',
    ]) {
      final src = File(path).readAsStringSync().replaceAll(comments, '');
      expect(re.hasMatch(src), isFalse, reason: path);
    }
  });
}
