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
  // Disable automatic PII enrichment; explicit envelope fields are stripped below.
  options.sendDefaultPii = false;
  options.beforeSend = (event, hint) {
    // Honour the in-app crash-reporting opt-out (Settings › Privacy):
    // when off, drop the event entirely. Defaults OFF; reads safely even
    // before the meta box is open (see HiveService).
    if (!HiveService.readCrashReportingEnabled()) return null;
    _sanitizeEventEnvelope(event);
    return event;
  };
  // The SDK does not also invoke beforeSend for performance transactions.
  options.beforeSendTransaction = (transaction, hint) {
    if (!HiveService.readCrashReportingEnabled()) return null;
    _sanitizeEventEnvelope(transaction);
    return transaction;
  };
}

void _sanitizeEventEnvelope(SentryEvent event) {
  event.user = null;
  final request = event.request;
  if (request != null) {
    event.request = SentryRequest(
      url: _sanitizedRequestUrl(request.url),
      method: request.method,
      headers: const {},
    );
  }
  // Structural allowlists: arbitrary extras/contexts can carry credentials
  // under innocent-looking keys. SDK 9.22 also copies root data to trace.data.
  // ignore: deprecated_member_use
  event.extra = null;
  final trace = event is SentryTransaction ? event.contexts.trace : null;
  event.contexts = Contexts(
    trace: trace == null
        ? null
        : SentryTraceContext(
            traceId: trace.traceId,
            spanId: trace.spanId,
            parentSpanId: trace.parentSpanId,
            replayId: trace.replayId,
            sampled: trace.sampled,
            operation: trace.operation,
            description: trace.description,
            status: trace.status,
            origin: trace.origin,
          ),
  );
  event.fingerprint = null;
}

String? _sanitizedRequestUrl(String? rawUrl) {
  if (rawUrl == null) return null;
  try {
    final parsed = Uri.parse(rawUrl);
    return Uri(
      scheme: parsed.scheme,
      host: parsed.hasAuthority ? parsed.host : null,
      port: parsed.hasPort ? parsed.port : null,
      path: parsed.path,
    ).toString();
  } on FormatException {
    // Uri can parse a URL successfully but throw when its lazy port getter is
    // read. Omit an invalid URL instead of aborting the remaining redaction.
    return null;
  }
}
