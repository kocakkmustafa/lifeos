import 'dart:convert';
import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:lifeos/domain/ai/mentor_chat.dart';
import 'package:lifeos/domain/consent/consent.dart' show AiDataClass;
import 'package:lifeos/core/safety/crisis_signal.dart' show anyLooksLikeCrisis;
import 'package:uuid/uuid.dart';

export 'package:lifeos/domain/ai/mentor_chat.dart'
    show AiChatTurn, AiChatExchange;

enum AiTextTask {
  journalExtract('journal_extract'),
  metricsExtract('metrics_extract'),
  ask('ask'),
  // F1.2 — anlatı → çok alanlı öğeler (NarrativeParseResult.fromGatewayJson).
  narrativeExtract('narrative_extract');

  const AiTextTask(this.wire);
  final String wire;
}

class AiGatewayException implements Exception {
  const AiGatewayException(
    this.code, {
    this.cause,
    this.stackTrace,
    this.outcomeUnknown = false,
    this.missing = const [],
    this.retryAfter,
  });
  final String code;

  /// LIFE-177g: how long the gateway asked us to wait (429 `rate_limit` /
  /// `concurrent_limit` only, from the `Retry-After` header). Null when the
  /// header is absent (e.g. `daily_limit`) or not a plain whole number of
  /// seconds in [minRetryAfterSeconds]..[maxRetryAfterSeconds].
  final Duration? retryAfter;
  static const minRetryAfterSeconds = 1;

  /// Above this the hint is dropped, not clamped: "try again in 4 hours" is
  /// not a rate-limit wait, so the generic "wait a moment" text is the
  /// honest one.
  static const maxRetryAfterSeconds = 3600;

  /// Accepts only decimal whole seconds (`30`). HTTP-date form, signs,
  /// fractions, blanks and out-of-range values give null.
  static Duration? parseRetryAfter(String? raw) {
    if (raw == null) return null;
    final v = raw.trim();
    if (!RegExp(r'^[0-9]{1,5}$').hasMatch(v)) return null;
    final s = int.parse(v);
    if (s < minRetryAfterSeconds || s > maxRetryAfterSeconds) return null;
    return Duration(seconds: s);
  }

  /// LIFE-218: data classes the server says lack consent (403
  /// `consent_required` only). Known [AiDataClass] names only, no duplicates,
  /// at most [maxMissing]; empty when absent or unreadable.
  final List<AiDataClass> missing;
  static const maxMissing = 4;

  /// Filters the server's `missing` array: unknown names, non-strings,
  /// duplicates and anything past [maxMissing] are dropped.
  static List<AiDataClass> parseMissing(Object? raw) {
    if (raw is! List) return const [];
    final known = {for (final c in AiDataClass.values) c.wire: c};
    final out = <AiDataClass>[];
    for (final item in raw) {
      final c = item is String ? known[item] : null;
      if (c != null && !out.contains(c)) out.add(c);
      if (out.length >= maxMissing) break;
    }
    return List.unmodifiable(out);
  }

  /// Raw transport error (diagnostics only; never shown to the user).
  final Object? cause;
  final StackTrace? stackTrace;

  /// True when a POST was sent but its result could not be read (LIFE-177).
  final bool outcomeUnknown;
  @override
  String toString() => 'AiGatewayException($code)';
}

class AiGatewaySession {
  const AiGatewaySession(this.userId, this.sessionId, this.accessToken);
  final String userId, sessionId, accessToken;
}

class AiTextDisclosure {
  const AiTextDisclosure(
    this.task,
    this.text,
    this.provider,
    this.model,
    this.dailyLimit, {
    this.history = const [],
    this.temporary = false,
  });
  final AiTextTask task;
  final String text, provider, model;
  final int dailyLimit;

  /// L2-057: the text comes from a temporary chat; the disclosure says what
  /// the server keeps of such a request (no text, no fingerprint of it).
  final bool temporary;

  /// Earlier turns of this on-device conversation that ride along with the
  /// question (`ask` only). Empty for every other task and for single-turn.
  final List<AiChatTurn> history;
}

/// Only prepare() can create a grant: exact text/task + account/session/epoch +
/// server policy version + explicit disclosure approval. No sync opt-in reuse.
class AiTextGrant {
  AiTextGrant._(
    this._owner,
    this.id,
    this.task,
    this.text,
    this._user,
    this._session,
    this._epoch,
    this._policy,
    this.history,
    this.temporary,
  );
  final Object _owner;
  final String id, text, _user, _session, _policy;
  final Object _epoch;
  final AiTextTask task;

  /// Exactly the window shown in the consent dialog; unmodifiable.
  final List<AiChatTurn> history;

  /// L2-057: sent with `temporary`, so the server keeps no fingerprint of
  /// the text; its request row keeps only what every request keeps (account,
  /// request id, sign-in session, time, task, plan, price list, token
  /// counts, cost, state). `aiShareTemporaryNote` says the same list.
  final bool temporary;
  Future<Object?>? _result;
}

class AiGatewayClient {
  AiGatewayClient({
    required this.enabled,
    required this.endpoint,
    required this.publishableKey,
    required this.client,
    required this.session,
    required this.epoch,
    required this.isWiping,
    required this.consentAllows,
    this.healthReportWaits = _never,
  });
  final bool enabled;
  final Uri endpoint;
  final String
  publishableKey; // Supabase public key, never a model provider key.
  final http.Client client;
  final AiGatewaySession? Function() session;
  final Object Function() epoch;
  final bool Function() isWiping;

  /// Yerel rıza kapısı (LIFE-155): [task] bu hesapta, bu cihazda şu an açık
  /// mı (R1 etkin + görevin sınıf tabanı). `false` iken kullanıcı metni taşıyan
  /// HİÇBİR çağrı yapılmaz (`prepare` ilk istekten ÖNCE, `execute` POST'tan
  /// önce reddeder; kod `consent_off`). Üstbilgi yoklaması ([checkAvailable])
  /// ve rıza yönetimi ([putConsent] / [deleteConsent]) kullanıcı içeriği
  /// taşımadığı için bu kapıya takılmaz.
  final bool Function(AiTextTask task, String accountId) consentAllows;

  /// L2-173: a health consent of this account has not reached the server yet
  /// and the request may hold health data. No text leaves then; refused like
  /// the server's own `consent_unavailable` (temporary, the text is kept).
  final bool Function(String accountId) healthReportWaits;
  static bool _never(String _) => false;

  void _checkConsent(AiTextTask task, String accountId) {
    if (!consentAllows(task, accountId)) {
      throw const AiGatewayException('consent_off');
    }
    if (healthReportWaits(accountId)) {
      throw const AiGatewayException('consent_unavailable');
    }
  }

  final Object _owner = Object();
  static const consentVersion = 'ai-text-v3';

  /// Gateway error bodies (`{"error": "<code>"}`) the client trusts, per HTTP
  /// status (LIFE-193; server contract: supabase/functions/ai-gateway/handler.ts
  /// and docs/AI_GATEWAY.md). Anything outside this table keeps the status's
  /// fixed public code, so a stray 403 can never open the purchase screen:
  /// - 403 `consent_required`: no active server consent record, or its scope
  ///   does not cover the requested sensitivity class (consent screen,
  ///   LIFE-155; never the paywall). Refused before quota is reserved.
  /// - 403 `entitlement_required`: trial/subscription decision (paywall).
  /// - 503 `consent_unavailable`: the consent record could not be read (or is
  ///   malformed); the gateway fails closed. Treated as a temporary error, not
  ///   a purchase decision.
  /// - 503 `service_paused` (L2-223): AI is stopped on the server for a while
  ///   (docs/SERVICE_STOP.md). Nothing was sent to a model and nothing was
  ///   counted against the account; the text stays. Never retried
  ///   automatically.
  /// - 422 `model_refused` / 502 `model_output_invalid` (YENI-46): the model
  ///   refused, or its output was unusable; measured usage is settled, so the
  ///   outcome is known (not `outcomeUnknown`). Never retried automatically
  ///   (a new request is a new charge). Any other 422/502 body (e.g. the
  ///   Supabase infrastructure's own 502) stays 'unavailable'.
  static const _bodyCodes = <int, Set<String>>{
    403: {'consent_required', 'entitlement_required'},
    409: {'review_required', 'request_not_retryable'},
    422: {'model_refused'},
    502: {'model_output_invalid'},
    503: {'consent_unavailable', 'service_paused'},
  };

  AiGatewaySession _current() {
    if (!enabled || endpoint.scheme != 'https' || publishableKey.isEmpty) {
      throw const AiGatewayException('disabled');
    }
    final s = session();
    if (s == null ||
        s.userId.isEmpty ||
        s.sessionId.isEmpty ||
        s.accessToken.isEmpty) {
      throw const AiGatewayException('signed_out');
    }
    if (isWiping()) throw const AiGatewayException('owner_changed');
    return s;
  }

  void _check(AiGatewaySession owner, Object revision) {
    final now = _current();
    if (now.userId != owner.userId ||
        now.sessionId != owner.sessionId ||
        !identical(epoch(), revision)) {
      throw const AiGatewayException('owner_changed');
    }
  }

  static bool _validPolicy(Object? raw) =>
      raw is Map<String, dynamic> &&
      raw['consentVersion'] == consentVersion &&
      raw['policyVersion'] is String &&
      raw['provider'] is String &&
      raw['model'] is String &&
      raw['dailyRequests'] is int &&
      raw['maxInputBytes'] is int &&
      (raw['dailyRequests'] as int) > 0 &&
      (raw['maxInputBytes'] as int) > 0 &&
      (raw['policyVersion'] as String).isNotEmpty &&
      (raw['provider'] as String).isNotEmpty &&
      (raw['model'] as String).isNotEmpty;

  /// Metadata-only probe; no user text is sent. True only when this build
  /// has the gateway, the user is signed in, and the server answers with a
  /// valid policy, which it does only once a provider key is configured.
  /// Every other state (build-disabled, signed out, `gateway_disabled`,
  /// `provider_unconfigured`, offline) is "not available", so AI entry
  /// points stay hidden until the key is added server side.
  Future<bool> checkAvailable() async {
    final AiGatewaySession owner;
    try {
      owner = _current();
    } on AiGatewayException {
      return false;
    }
    try {
      return _validPolicy(await _http('GET', owner));
    } on AiGatewayException catch (e) {
      // Configured, but the last result of this account is still unknown (the
      // server ends that after ten minutes); the entry stays visible so the
      // user sees that message, not silence.
      return e.code == 'review_required';
    }
  }

  /// Server bound on history messages; 0 when the deployed gateway predates
  /// multi-turn (field absent), so the client stays single-turn there.
  static int _maxHistory(Map<String, dynamic> raw) {
    final n = raw['maxHistoryMessages'];
    return n is int && n > 0 ? n : 0;
  }

  /// [conversation] is the on-device mentor chat so far (`ask` only). The
  /// window actually sent is chosen here from the server's limits and shown
  /// in the disclosure; nothing outside that window leaves the device.
  Future<AiTextGrant> prepare(
    AiTextTask task,
    String text, {
    required Future<bool> Function(AiTextDisclosure) approve,
    List<AiChatExchange> conversation = const [],
    bool temporary = false,
  }) async {
    // L2-103: a text, or a chat window, with a crisis signal never leaves
    // the device, whichever screen asks; the caller shows the crisis card.
    if (anyLooksLikeCrisis([
      text,
      for (final e in conversation) ...[e.question, e.answer],
    ])) {
      throw const AiGatewayException('crisis');
    }
    if (conversation.isNotEmpty && task != AiTextTask.ask) {
      throw const AiGatewayException('input_limit');
    }
    final owner = _current();
    _checkConsent(task, owner.userId);
    final revision = epoch();
    if (text.trim().isEmpty || utf8.encode(text).length > 16384) {
      throw const AiGatewayException('input_limit');
    }
    // Metadata only: the selected text has not left the device at this stage.
    final raw = await _http('GET', owner);
    _check(owner, revision);
    if (!_validPolicy(raw)) throw const AiGatewayException('unavailable');
    raw as Map<String, dynamic>;
    // L2-057: a server that cannot take a temporary request would keep a
    // fingerprint of the text; the text then does not leave the device.
    if (temporary && raw['temporaryRequests'] != true) {
      throw const AiGatewayException('unavailable');
    }
    if (utf8.encode(text).length > (raw['maxInputBytes'] as int)) {
      throw const AiGatewayException('input_limit');
    }
    final history = List<AiChatTurn>.unmodifiable(
      selectChatWindow(
        conversation,
        question: text,
        maxMessages: _maxHistory(raw),
        maxBytes: raw['maxInputBytes'] as int,
      ),
    );
    final allowed = await approve(
      AiTextDisclosure(
        task,
        text,
        raw['provider'] as String,
        raw['model'] as String,
        raw['dailyRequests'] as int,
        history: history,
        temporary: temporary,
      ),
    );
    _check(owner, revision);
    if (!allowed) throw const AiGatewayException('consent_required');
    return AiTextGrant._(
      _owner,
      const Uuid().v4(),
      task,
      text,
      owner.userId,
      owner.sessionId,
      revision,
      raw['policyVersion'] as String,
      history,
      temporary,
    );
  }

  /// Sunucudaki rıza kaydını yazar (`PUT`). [scope] `normal` içermelidir;
  /// başka sınıflar kullanıcının açık seçimidir. Çağıran PUT/DELETE'i SIRAYLA
  /// bekler (sunucu iç içe geçmeyi sıralamaz). [account]: çağrının ait olduğu
  /// hesap; oturum başka hesaba geçtiyse HİÇBİR istek yapılmaz (`owner_changed`).
  Future<void> putConsent(List<String> scope, {required String account}) async {
    if (!scope.contains('normal')) {
      throw ArgumentError.value(scope, 'scope', 'must contain normal');
    }
    final owner = _current();
    if (owner.userId != account) {
      throw const AiGatewayException('owner_changed');
    }
    final revision = epoch();
    await _http(
      'PUT',
      owner,
      body: {'consentVersion': consentVersion, 'scope': scope},
    );
    _check(owner, revision);
  }

  /// Sunucudaki rıza kaydını siler (`DELETE`, tekrar çağrılabilir).
  Future<void> deleteConsent({required String account}) async {
    final owner = _current();
    if (owner.userId != account) {
      throw const AiGatewayException('owner_changed');
    }
    final revision = epoch();
    await _http('DELETE', owner);
    _check(owner, revision);
  }

  void checkGrant(AiTextGrant grant, AiTextTask task, String text) {
    final owner = _current();
    _check(owner, grant._epoch);
    if (!identical(grant._owner, _owner) ||
        grant._user != owner.userId ||
        grant._session != owner.sessionId ||
        grant.task != task ||
        grant.text != text) {
      throw const AiGatewayException('consent_changed');
    }
  }

  Future<Object?> execute(AiTextGrant grant, AiTextTask task, String text) {
    checkGrant(grant, task, text);
    final owner = _current();
    // Geri çekme bir sonraki isteği durdurur: onay penceresi ile gönderme
    // arasında izin kapanmış olabilir. Zaten başlamış istek paylaşılır.
    if (grant._result == null) _checkConsent(task, owner.userId);
    // Both double taps and a later reuse share the same terminal Future/id.
    // Timeout does not mint a new id or silently retry a potentially billed call.
    return grant._result ??= _execute(grant, owner);
  }

  Future<Object?> _execute(AiTextGrant grant, AiGatewaySession owner) async {
    final raw = await _http(
      'POST',
      owner,
      body: {
        'id': grant.id,
        'task': grant.task.wire,
        'text': grant.text,
        if (grant.history.isNotEmpty)
          'history': [for (final t in grant.history) t.toWire()],
        'consentVersion': consentVersion,
        'policyVersion': grant._policy,
        if (grant.temporary) 'temporary': true,
      },
    );
    _check(owner, grant._epoch);
    if (raw is! Map<String, dynamic> ||
        raw['id'] != grant.id ||
        !raw.containsKey('result')) {
      throw const AiGatewayException('unavailable', outcomeUnknown: true);
    }
    return raw['result'];
  }

  Future<Object?> _http(
    String method,
    AiGatewaySession owner, {
    Object? body,
  }) async {
    try {
      return await _httpOnce(
        method,
        owner,
        body: body,
      ).timeout(const Duration(seconds: 35));
    } on AiGatewayException {
      rethrow;
    } catch (e, st) {
      throw _transportFailure(method, e, st);
    }
  }

  /// A transport error. A POST that failed this way may or may not have been
  /// processed, so it is "outcome unknown" and is never retried (LIFE-177).
  static AiGatewayException _transportFailure(
    String method,
    Object cause,
    StackTrace st,
  ) => AiGatewayException(
    method == 'POST' ? 'review_required' : 'unavailable',
    cause: cause,
    stackTrace: st,
    outcomeUnknown: method == 'POST',
  );

  Future<Object?> _httpOnce(
    String method,
    AiGatewaySession owner, {
    Object? body,
  }) async {
    try {
      final request = http.Request(method, endpoint)..followRedirects = false;
      request.headers.addAll({
        'Authorization': 'Bearer ${owner.accessToken}',
        'apikey': publishableKey,
        'Content-Type': 'application/json',
      });
      if (body != null) request.body = jsonEncode(body);
      final response = await client
          .send(request)
          .timeout(const Duration(seconds: 35));
      if (response.statusCode != 200) {
        var code = switch (response.statusCode) {
          401 => 'signed_out',
          // LIFE-193: a bare 403 is NOT a purchase decision. Only the body the
          // gateway sends (below) says whether it is a missing consent record
          // or a trial/subscription decision (owner rule 2026-10-21); anything
          // else stays a plain "unavailable" and never opens the paywall.
          409 => 'request_conflict',
          429 => 'limit',
          _ => 'unavailable',
        };
        // Only bounded, allowlisted status codes enter the UI. Never show an
        // upstream body; do not retry a POST whose bill/result is unknown.
        final errorBytes = <int>[];
        final stream = StreamIterator(response.stream);
        final elapsed = Stopwatch()..start();
        var complete = false;
        try {
          while (true) {
            final remaining = const Duration(seconds: 2) - elapsed.elapsed;
            if (remaining <= Duration.zero) break;
            if (!await stream.moveNext().timeout(remaining)) {
              complete = true;
              break;
            }
            if (errorBytes.length + stream.current.length > 1024) break;
            errorBytes.addAll(stream.current);
          }
        } catch (_) {
          // Unreadable error body: keep the fixed public fallback code.
          complete = false;
        } finally {
          await stream.cancel();
        }
        final allowed = _bodyCodes[response.statusCode];
        var missing = const <AiDataClass>[];
        if (allowed != null && complete) {
          Object? detail;
          try {
            detail = jsonDecode(utf8.decode(errorBytes));
          } on FormatException {
            detail = null; // Never expose upstream details.
          }
          if (detail is Map<String, dynamic> &&
              allowed.contains(detail['error'])) {
            code = detail['error'] as String;
            if (response.statusCode == 403 && code == 'consent_required') {
              missing = AiGatewayException.parseMissing(detail['missing']);
            }
          }
        }
        throw AiGatewayException(
          code,
          missing: missing,
          retryAfter: response.statusCode == 429
              ? AiGatewayException.parseRetryAfter(
                  response.headers['retry-after'],
                )
              : null,
        );
      }
      final bytes = <int>[];
      await for (final chunk in response.stream.timeout(
        const Duration(seconds: 5),
      )) {
        if (bytes.length + chunk.length > 65536) {
          throw AiGatewayException(
            'unavailable',
            outcomeUnknown: method == 'POST',
          );
        }
        bytes.addAll(chunk);
      }
      return jsonDecode(utf8.decode(bytes));
    } on AiGatewayException {
      rethrow;
    } catch (e, st) {
      throw _transportFailure(method, e, st);
    }
  }
}
