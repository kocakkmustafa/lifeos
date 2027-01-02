import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:lifeos/core/privacy/crash_reporting_gate.dart';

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
  // sentry_flutter 10 defaults to streaming spans, which bypass
  // `beforeSendTransaction` (the gate below). Keep the transaction lifecycle
  // so every trace payload still passes the consent/sanitising gate.
  options.traceLifecycle = SentryTraceLifecycle.static;
  // Disable automatic PII enrichment; explicit envelope fields are stripped below.
  options.sendDefaultPii = false;
  // Release-mode debugPrint and native breadcrumbs can include private record
  // contents. Collect only the finite Dart lifecycle vocabulary below.
  options.enablePrintBreadcrumbs = false;
  options.enableAutoNativeBreadcrumbs = false;
  options.enableAppLifecycleBreadcrumbs = true;
  // L2-148: the handlers of the platform (iOS: all crashes; Android: uncaught
  // Java/Kotlin errors) write their report without passing `beforeSend` below,
  // so the SDK does not start them. L2-198: on Android and iOS the app starts
  // the native part itself, with the same filter among its options, and with it
  // that handler (`CrashReports.kt` and `CrashReports` in `AppDelegate.swift`,
  // called by `CrashReportingRuntime`); on macOS it stays off. A crash in native
  // code is reported at the next start and passes that filter too.
  options.enableNativeCrashHandling = false;
  options.beforeBreadcrumb = (breadcrumb, hint) {
    if (!crashReportingAllowed()) return null;
    return _sanitizedBreadcrumb(breadcrumb);
  };
  options.beforeSend = (event, hint) {
    // Honour the in-app crash-reporting opt-out (Settings › Privacy):
    // when off, drop the event entirely. Defaults OFF; reads safely even
    // before the meta box is open (see HiveService).
    if (!crashReportingAllowed()) return null;
    _sanitizeEventEnvelope(event);
    return event;
  };
  // The SDK does not also invoke beforeSend for performance transactions.
  options.beforeSendTransaction = (transaction, hint) {
    if (!crashReportingAllowed()) return null;
    _sanitizeEventEnvelope(transaction);
    return transaction;
  };
}

void _sanitizeEventEnvelope(SentryEvent event) {
  event.user = null;
  // Reapply at dispatch: directly supplied event breadcrumbs do not necessarily
  // pass through the scope's beforeBreadcrumb hook. Never mutate shared crumbs.
  final breadcrumbs = event.breadcrumbs;
  if (breadcrumbs != null) {
    event.breadcrumbs = breadcrumbs
        .map(_sanitizedBreadcrumb)
        .whereType<Breadcrumb>()
        .toList();
  }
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
  _dropErrorText(event);
}

/// L2-148: an error text is written by whoever threw it and can quote what the
/// user typed ("Invalid value: ..."). Type, place and stack find the fault; the
/// texts around them stay on the phone. Built anew from the fields that are
/// kept, so a field a later SDK adds does not slip through.
void _dropErrorText(SentryEvent event) {
  event
    ..message = null
    ..tags = null
    ..culprit = null
    ..logger = null
    ..serverName = null
    ..exceptions = event.exceptions?.map(_withoutText).toList()
    ..threads = event.threads
        ?.map(
          (thread) => SentryThread(
            id: thread.id,
            crashed: thread.crashed,
            current: thread.current,
            stacktrace: _codeOnly(thread.stacktrace),
          ),
        )
        .toList();
  // For an error this is the open route, which can hold the id of a record. A
  // trace needs its name.
  if (event is! SentryTransaction) event.transaction = null;
}

SentryException _withoutText(SentryException error) {
  final mechanism = error.mechanism;
  return SentryException(
    type: error.type,
    value: null,
    module: error.module,
    threadId: error.threadId,
    stackTrace: _codeOnly(error.stackTrace),
    mechanism: mechanism == null
        ? null
        : Mechanism(
            type: mechanism.type,
            handled: mechanism.handled,
            synthetic: mechanism.synthetic,
            isExceptionGroup: mechanism.isExceptionGroup,
            exceptionId: mechanism.exceptionId,
            parentId: mechanism.parentId,
          ),
  );
}

/// Where in the code, without source lines and variable values.
SentryStackTrace? _codeOnly(SentryStackTrace? trace) {
  if (trace == null) return null;
  return SentryStackTrace(
    lang: trace.lang,
    snapshot: trace.snapshot,
    // Needed to read the stack of a build with shortened names.
    // ignore: invalid_use_of_internal_member
    baseAddr: trace.baseAddr,
    // Needed for the same reason as the line above.
    // ignore: invalid_use_of_internal_member
    buildId: trace.buildId,
    frames: [
      for (final frame in trace.frames)
        SentryStackFrame(
          absPath: frame.absPath,
          fileName: frame.fileName,
          function: frame.function,
          module: frame.module,
          lineNo: frame.lineNo,
          colNo: frame.colNo,
          inApp: frame.inApp,
          package: frame.package,
          native: frame.native,
          platform: frame.platform,
          imageAddr: frame.imageAddr,
          symbolAddr: frame.symbolAddr,
          instructionAddr: frame.instructionAddr,
          rawFunction: frame.rawFunction,
          stackStart: frame.stackStart,
          symbol: frame.symbol,
        ),
    ],
  );
}

Breadcrumb? _sanitizedBreadcrumb(Breadcrumb? breadcrumb) {
  try {
    if (breadcrumb == null ||
        breadcrumb.category != 'app.lifecycle' ||
        breadcrumb.type != 'navigation') {
      return null;
    }
    final state = breadcrumb.data?['state'];
    if (state is! String ||
        !const {
          'resumed',
          'inactive',
          'paused',
          'detached',
          'hidden',
        }.contains(state)) {
      return null;
    }
    // Reconstruct rather than copying: message, arbitrary data and SDK unknown
    // fields must not survive even on an otherwise valid lifecycle breadcrumb.
    return Breadcrumb(
      category: 'app.lifecycle',
      type: 'navigation',
      timestamp: breadcrumb.timestamp,
      level: SentryLevel.info,
      data: {'state': state},
    );
  } catch (_) {
    // Lazy cast maps can throw on lookup. SDK beforeBreadcrumb errors fall back
    // to the original crumb, so reject malformed input without throwing/logging.
    return null;
  }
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
