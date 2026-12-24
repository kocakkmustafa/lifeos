import 'dart:async';

import 'package:http/http.dart' as http;

/// L2-117: one sign-in, sign-up or mail request that the form has given up on.
///
/// The auth library saves a session as soon as its HTTP answer is read. A
/// request that the form already called "try again" must therefore never
/// deliver its answer: otherwise a sign-in that lands late would take the
/// place of a newer one, and the app's listeners would see an account the
/// person no longer asked for.
final class AuthCallAbandon {
  /// Zone key under which [runAbandonable] hands the signal to
  /// [AbandonableAuthHttpClient].
  static final Object zoneKey = Object();

  final Completer<void> _abandoned = Completer<void>();

  bool get isAbandoned => _abandoned.isCompleted;

  void abandon() {
    if (!_abandoned.isCompleted) _abandoned.complete();
  }

  Future<void> get whenAbandoned => _abandoned.future;

  void throwIfAbandoned(Uri url) {
    if (isAbandoned) {
      throw http.ClientException('Auth request abandoned', url);
    }
  }
}

/// Runs [call] so that every HTTP request it makes through an
/// [AbandonableAuthHttpClient] is bound to [signal].
Future<T> runAbandonable<T>(
  AuthCallAbandon signal,
  Future<T> Function() call,
) => runZoned(call, zoneValues: {AuthCallAbandon.zoneKey: signal});

/// HTTP client of the auth library: a request made inside [runAbandonable]
/// fails, instead of answering, once its call was abandoned. The whole answer
/// is read here first and checked again, so the library never reads a body
/// that arrived after the limit. Requests outside such a call pass unchanged.
///
/// What it does not do: call back a request that already left (or that the
/// start gate releases later). The server may still act on it; this device
/// never takes its answer.
class AbandonableAuthHttpClient extends http.BaseClient {
  AbandonableAuthHttpClient(this._inner);

  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final signal = Zone.current[AuthCallAbandon.zoneKey];
    if (signal is! AuthCallAbandon) return _inner.send(request);
    signal.throwIfAbandoned(request.url);
    final sent = _inner.send(request);
    var taken = false;
    // An answer that loses the race is drained, so its connection is freed.
    unawaited(
      signal.whenAbandoned.then(
        (_) => sent.then((late) {
          if (!taken) late.stream.listen(null).cancel();
        }, onError: (_) {}),
      ),
    );
    final streamed = await Future.any<http.StreamedResponse>([
      sent,
      signal.whenAbandoned.then<http.StreamedResponse>(
        (_) =>
            throw http.ClientException('Auth request abandoned', request.url),
      ),
    ]);
    taken = true;
    final bytes = await streamed.stream.toBytes();
    signal.throwIfAbandoned(request.url);
    return http.StreamedResponse(
      Stream.value(bytes),
      streamed.statusCode,
      contentLength: bytes.length,
      request: streamed.request,
      headers: streamed.headers,
      isRedirect: streamed.isRedirect,
      persistentConnection: streamed.persistentConnection,
      reasonPhrase: streamed.reasonPhrase,
    );
  }

  @override
  void close() => _inner.close();
}
