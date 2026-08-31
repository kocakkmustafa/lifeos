import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:lifeos/core/storage/hive_service.dart';

/// Applies LIFEOS-P0-01's consent gates to [options].
///
/// Extracted out of `main.dart` so `test/core/privacy/sentry_network_gate_test.dart`
/// exercises the exact same configuration the app boots with, instead of a
/// re-implementation that could silently drift from production behaviour.
void configureSentryPrivacyGates(SentryFlutterOptions options) {
  // Auto session tracking sends a session envelope at init/foreground time
  // over a path `beforeSend`/`beforeSendTransaction` never see (those only
  // filter error/transaction events). `BootScreen` — not this function —
  // owns `HiveService.init()`, so the user's real consent can't be read yet
  // this early in boot; unconditionally off is the only way to guarantee
  // zero egress before consent for every user, including ones who haven't
  // decided yet. Crash/error reporting itself stays consent-gated below,
  // which runs late enough (at actual error time) for Hive to be open.
  options.enableAutoSessionTracking = false;
  // Privacy-first: never ship user PII to Sentry.
  options.sendDefaultPii = false;
  options.beforeSend = (event, hint) {
    // Honour the in-app crash-reporting opt-out (Settings › Privacy):
    // when off, drop the event entirely. Defaults OFF; reads safely even
    // before the meta box is open (see HiveService).
    if (!HiveService.readCrashReportingEnabled()) return null;
    // Strip obvious PII envelopes before transmission. The wider
    // PII filtering layer lives in core/error/error_handler.dart.
    event.user = null;
    final request = event.request;
    if (request != null) {
      final rawUrl = request.url;
      final parsed = rawUrl == null ? null : Uri.tryParse(rawUrl);
      event.request = SentryRequest(
        url: parsed == null
            ? null
            : Uri(
                scheme: parsed.scheme,
                host: parsed.host,
                port: parsed.hasPort ? parsed.port : null,
                path: parsed.path,
              ).toString(),
        method: request.method,
        headers: const {},
      );
    }
    // Provider diagnostics are deliberately structural allowlists. Arbitrary
    // extras/contexts can contain credentials under innocent-looking keys,
    // so they are never forwarded from a provider failure event.
    // ignore: deprecated_member_use
    event.extra = null;
    event.contexts = Contexts();
    event.fingerprint = null;
    return event;
  };
  // Same opt-out for performance transactions.
  options.beforeSendTransaction = (transaction, hint) {
    if (!HiveService.readCrashReportingEnabled()) return null;
    return transaction;
  };
}
