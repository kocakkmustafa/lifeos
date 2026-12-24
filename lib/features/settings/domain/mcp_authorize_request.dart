import 'package:lifeos/features/brain/domain/mcp_access.dart';

/// L2-167: a client's request for access, as it reaches the app through the
/// authorization endpoint (OAuth 2.1 code grant, public client, PKCE S256).
///
/// Only the form is checked here. Whether the client is entered and the
/// return address is one of its own is asked of the server before the person
/// sees anything; until then the request is never answered by a redirect.
class McpAuthorizeRequest {
  const McpAuthorizeRequest({
    required this.clientId,
    required this.redirectUri,
    required this.codeChallenge,
    required this.resource,
    required this.askedCategories,
    this.state,
  });

  final String clientId;
  final Uri redirectUri;
  final String codeChallenge;
  final String resource;

  /// The areas the client named in `scope`; empty when it named none (the
  /// person chooses from all then).
  final Set<McpCategory> askedCategories;

  /// Given back unchanged with the answer; never shown, never stored.
  final String? state;

  /// One request is answered once: a second approval of the same request
  /// returns the first answer.
  String get key =>
      '$clientId\n${redirectUri.toString()}\n$codeChallenge\n${state ?? ''}';

  /// Host of the return address, shown beside the client's name.
  String get returnHost => redirectUri.hasPort
      ? '${redirectUri.host}:${redirectUri.port}'
      : redirectUri.host;

  /// The answer to the client: [params] added to the return address, with the
  /// state given back.
  Uri answer(Map<String, String> params) {
    final query = <String, String>{
      ...redirectUri.queryParameters,
      ...params,
      if (state != null) 'state': state!,
    };
    return redirectUri.replace(queryParameters: query);
  }

  @override
  String toString() => 'McpAuthorizeRequest($clientId)';
}

/// Why a request was refused before anything was shown.
enum McpRequestRefusal { malformed, wrongTarget }

final RegExp _clientId = RegExp(r'^[A-Za-z0-9._-]{3,64}$');
final RegExp _challenge = RegExp(r'^[A-Za-z0-9_-]{43}$');
final RegExp _printable = RegExp(r'^[\x21-\x7e]+$');

/// Parses the request. [resource] is this app's own target; another one is
/// refused. Returns the request or the refusal.
(McpAuthorizeRequest?, McpRequestRefusal?) parseMcpAuthorizeRequest(
  Uri uri, {
  required String resource,
}) {
  const malformed = (null, McpRequestRefusal.malformed);
  final Map<String, List<String>> q;
  try {
    q = uri.queryParametersAll;
  } on FormatException {
    return malformed;
  }
  String? one(String name) {
    final all = q[name];
    return all != null && all.length == 1 ? all.first : null;
  }

  // A name sent twice is no answer to which one counts.
  if (q.values.any((v) => v.length != 1)) return malformed;
  final clientId = one('client_id');
  final redirect = one('redirect_uri');
  final challenge = one('code_challenge');
  if (one('response_type') != 'code' ||
      clientId == null ||
      !_clientId.hasMatch(clientId) ||
      redirect == null ||
      redirect.length > 500 ||
      !_printable.hasMatch(redirect) ||
      challenge == null ||
      !_challenge.hasMatch(challenge) ||
      one('code_challenge_method') != 'S256') {
    return malformed;
  }
  final Uri back;
  try {
    back = Uri.parse(redirect);
  } on FormatException {
    return malformed;
  }
  final httpsBack =
      back.scheme == 'https' && back.host.isNotEmpty && back.userInfo.isEmpty;
  final loopBack =
      back.scheme == 'http' &&
      back.host == '127.0.0.1' &&
      back.hasPort &&
      back.userInfo.isEmpty;
  if ((!httpsBack && !loopBack) || back.hasFragment) return malformed;
  final state = one('state');
  if (state != null && (state.length > 500 || !_printable.hasMatch(state))) {
    return malformed;
  }
  final asked = <McpCategory>{};
  final scope = one('scope');
  if (scope != null && scope.trim().isNotEmpty) {
    for (final s in scope.trim().split(RegExp(r' +'))) {
      final c = McpCategory.values
          .where((c) => 'read:${c.name}' == s)
          .firstOrNull;
      if (c == null) return malformed;
      asked.add(c);
    }
  }
  if (one('resource') != resource) return (null, McpRequestRefusal.wrongTarget);
  return (
    McpAuthorizeRequest(
      clientId: clientId,
      redirectUri: back,
      codeChallenge: challenge,
      resource: resource,
      askedCategories: asked,
      state: state,
    ),
    null,
  );
}
