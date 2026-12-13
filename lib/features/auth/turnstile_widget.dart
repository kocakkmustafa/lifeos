import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:lifeos/l10n/app_localizations.dart';

/// Cloudflare Turnstile site key (LIFE-238). Public by design; the secret key
/// lives only on the Supabase side. Empty means "CAPTCHA not configured": the
/// widget is never shown and no `captchaToken` is sent.
final turnstileSiteKeyProvider = Provider<String>(
  (ref) => const String.fromEnvironment('TURNSTILE_SITE_KEY'),
);

/// `webview_flutter` ships implementations only for Android, iOS and macOS
/// (not web, Linux or Windows). Elsewhere the WebViewController must never be
/// built, so the challenge is treated as not configured: no widget, requests
/// go without a token, and a server-side `captcha_failed` takes the existing
/// error path.
bool turnstileSupportedOnPlatform() {
  if (kIsWeb) return false;
  return switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.macOS => true,
    _ => false,
  };
}

/// Whether the CAPTCHA is active: a site key is set and the platform can host it.
final turnstileActiveSiteKeyProvider = Provider<String>((ref) {
  final key = ref.watch(turnstileSiteKeyProvider);
  return turnstileSupportedOnPlatform() ? key : '';
});

/// Origin Turnstile validates against its widget's hostname list (the
/// hostname must be listed in the Cloudflare widget; unverified on device).
const turnstileBaseUrl = 'https://yulalab.com/';

/// Platform seam: hosts the page that runs Turnstile. Tests replace it; the
/// default is a `webview_flutter` view.
abstract interface class TurnstileHost {
  Widget build(BuildContext context);

  /// Ask the page for a fresh challenge (tokens are single-use).
  Future<void> reset();
}

typedef TurnstileHostFactory =
    TurnstileHost Function({
      required String html,
      required String baseUrl,
      required void Function(String message) onMessage,
    });

final turnstileHostFactoryProvider = Provider<TurnstileHostFactory>(
  (ref) => _WebViewTurnstileHost.new,
);

/// Lets the owner request a new challenge after every submission.
class TurnstileController {
  Future<void> Function()? _reset;

  Future<void> reset() async => _reset?.call();
}

/// Builds the page. The site key is embedded as a JS string literal with
/// `<` written as the `\x3c` escape so it cannot close the script element.
String turnstileHtml(String siteKey) {
  final key = jsonEncode(siteKey).replaceAll('<', r'\x3c');
  return '''
<!DOCTYPE html>
<html><head>
<meta name="viewport" content="width=device-width,initial-scale=1">
<script src="https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit&onload=lifeosTurnstileLoaded" async defer></script>
<style>html,body{margin:0;background:transparent}</style>
</head><body><div id="w"></div>
<script>
var wid = null;
function post(m){ TurnstileBridge.postMessage(JSON.stringify(m)); }
function lifeosTurnstileLoaded(){
  wid = turnstile.render('#w', {
    sitekey: $key,
    callback: function(t){ post({type:'token', token:t}); },
    'error-callback': function(){ post({type:'error'}); },
    'expired-callback': function(){ post({type:'expired'}); }
  });
}
function lifeosTurnstileReset(){ if (wid !== null) turnstile.reset(wid); }
</script></body></html>''';
}

/// The challenge page may only stay on its own document or load Cloudflare's
/// challenge frames; any other navigation (a link, a redirect) is blocked so
/// no other page can run inside the WebView or post to the bridge.
bool turnstileNavigationAllowed(String url, {required String baseUrl}) {
  if (url == baseUrl || url == 'about:blank' || url == 'about:srcdoc') {
    return true;
  }
  final uri = Uri.tryParse(url);
  return uri != null &&
      uri.scheme == 'https' &&
      uri.host == 'challenges.cloudflare.com';
}

class _WebViewTurnstileHost implements TurnstileHost {
  _WebViewTurnstileHost({
    required String html,
    required String baseUrl,
    required void Function(String message) onMessage,
  }) : _controller = WebViewController()
         ..setJavaScriptMode(JavaScriptMode.unrestricted)
         ..setBackgroundColor(Colors.transparent)
         ..setNavigationDelegate(
           NavigationDelegate(
             onNavigationRequest: (request) =>
                 turnstileNavigationAllowed(request.url, baseUrl: baseUrl)
                 ? NavigationDecision.navigate
                 : NavigationDecision.prevent,
           ),
         )
         ..addJavaScriptChannel(
           'TurnstileBridge',
           onMessageReceived: (m) => onMessage(m.message),
         )
         ..loadHtmlString(html, baseUrl: baseUrl);

  final WebViewController _controller;

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _controller);

  @override
  Future<void> reset() => _controller.runJavaScript('lifeosTurnstileReset()');
}

/// Turnstile challenge. Reports a token through [onToken]; reports `null`
/// when the token is gone (error, expiry, or after [TurnstileController.reset]).
class TurnstileWidget extends ConsumerStatefulWidget {
  const TurnstileWidget({
    super.key,
    required this.siteKey,
    required this.onToken,
    this.controller,
  });

  final String siteKey;
  final ValueChanged<String?> onToken;
  final TurnstileController? controller;

  @override
  ConsumerState<TurnstileWidget> createState() => _TurnstileWidgetState();
}

class _TurnstileWidgetState extends ConsumerState<TurnstileWidget> {
  late final TurnstileHost _host;

  @override
  void initState() {
    super.initState();
    _host = ref.read(turnstileHostFactoryProvider)(
      html: turnstileHtml(widget.siteKey),
      baseUrl: turnstileBaseUrl,
      onMessage: _onMessage,
    );
    widget.controller?._reset = _resetChallenge;
  }

  @override
  void dispose() {
    if (widget.controller?._reset == _resetChallenge) {
      widget.controller?._reset = null;
    }
    super.dispose();
  }

  Future<void> _resetChallenge() async {
    widget.onToken(null);
    await _host.reset();
  }

  void _onMessage(String raw) {
    if (!mounted) return;
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return;
    }
    if (decoded is! Map) return;
    switch (decoded['type']) {
      case 'token':
        final token = decoded['token'];
        if (token is String && token.isNotEmpty) widget.onToken(token);
      case 'error':
      case 'expired':
        _resetChallenge();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: AppLocalizations.of(context)!.authCaptchaLabel,
      child: SizedBox(height: 72, child: _host.build(context)),
    );
  }
}
