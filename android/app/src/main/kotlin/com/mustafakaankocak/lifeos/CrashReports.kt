package com.mustafakaankocak.lifeos

import android.content.Context
import io.sentry.Breadcrumb
import io.sentry.Hint
import io.sentry.ScopesAdapter
import io.sentry.Sentry
import io.sentry.SentryEvent
import io.sentry.SentryLevel
import io.sentry.SentryOptions
import io.sentry.UncaughtExceptionHandlerIntegration
import io.sentry.android.core.SentryAndroid
import io.sentry.android.core.SentryAndroidOptions
import io.sentry.protocol.DebugMeta
import io.sentry.protocol.Mechanism
import io.sentry.protocol.SentryException
import io.sentry.protocol.SentryStackFrame
import io.sentry.protocol.SentryStackTrace
import io.sentry.protocol.SentryThread

/**
 * L2-198: the reports of the Android side, with the same filter as the Dart
 * side (`lib/core/services/sentry_privacy_gate.dart`).
 *
 * The app starts the Android SDK itself (`autoInitializeNativeSdk = false`):
 * while it starts, the SDK already sends what a crash in native code left in
 * the last run, so the filter is one of the options it starts with. Dart calls
 * [start] over `lifeos.crash_reports`, only when crash reporting is on, and
 * then [turnOn] sets the handler for uncaught Java and Kotlin errors. The SDK
 * applies `beforeSend` before it stores or sends a report.
 */
object CrashReports {
    const val CHANNEL = "lifeos.crash_reports"

    /** The answer Dart gave last; without a yes no report is made. */
    @Volatile
    private var allowed = false

    private var handler: UncaughtExceptionHandlerIntegration? = null
    private var handlerOptions: SentryOptions? = null

    /** True while the SDK that runs is the one [start] started. */
    private var started = false

    /**
     * Called when crash reporting is on. Starts the SDK, or keeps the one that
     * runs already (the process outlives the screen). False: it does not run.
     */
    @Synchronized
    fun start(context: Context, dsn: String?, environment: String?): Boolean {
        if (started && Sentry.isEnabled()) return true
        if (dsn.isNullOrEmpty()) return false
        SentryAndroid.init(context) { options -> configure(options, dsn, environment) }
        started = Sentry.isEnabled()
        return started
    }

    /** What the SDK starts with; the filter is in place before anything is sent. */
    @Suppress("DEPRECATION") // isSendDefaultPii: this SDK version still reads it.
    internal fun configure(options: SentryAndroidOptions, dsn: String, environment: String?) {
        setFilter(options)
        allowed = true
        options.dsn = dsn
        options.environment = environment
        // As in `configureSentryPrivacyGates`: no sessions, no personal data, no
        // notes of the SDK's own; the lifecycle words come from Dart.
        options.isEnableAutoSessionTracking = false
        options.isSendDefaultPii = false
        options.enableAllAutoBreadcrumbs(false)
        // [turnOn] sets this handler; reports of a frozen app stay off.
        options.isEnableUncaughtExceptionHandler = false
        options.isAnrEnabled = false
        // Dart names the trace.
        options.isEnableAutoTraceIdGeneration = false
        // The names the Flutter plugin gives the two parts.
        options.sdkVersion?.name = "sentry.java.android.flutter"
        options.nativeSdkName = "sentry.native.android.flutter"
    }

    private fun setFilter(options: SentryOptions) {
        options.beforeSend = SentryOptions.BeforeSendCallback { event, hint ->
            if (allowed) CrashReportFilter.apply(event, hint) else null
        }
    }

    /** Called when crash reporting is on. False: the SDK is not running, nothing was set. */
    @Synchronized
    fun turnOn(): Boolean {
        if (!Sentry.isEnabled()) {
            turnOff()
            return false
        }
        val scopes = ScopesAdapter.getInstance()
        val options = scopes.options
        setFilter(options)
        allowed = true
        if (handler != null && handlerOptions === options) return true
        handler?.close()
        options.isEnableUncaughtExceptionHandler = true
        val added = UncaughtExceptionHandlerIntegration()
        // In the SDK's own list, so that closing the SDK takes it out too.
        options.addIntegration(added)
        added.register(scopes, options)
        handler = added
        handlerOptions = options
        return true
    }

    /** Called when crash reporting is off. Closes the SDK that [start] started. */
    @Synchronized
    fun turnOff() {
        allowed = false
        handler?.close()
        handler = null
        handlerOptions = null
        if (started) Sentry.close()
        started = false
    }
}

/**
 * Type, place and stack find the fault; the texts around them stay on the
 * phone. The report is built anew from the fields that are kept, so a field a
 * later SDK adds does not slip through.
 */
internal object CrashReportFilter {
    private val lifecycleStates = setOf("resumed", "inactive", "paused", "detached", "hidden")

    fun apply(event: SentryEvent, hint: Hint): SentryEvent {
        hint.clearAttachments()
        hint.screenshot = null
        hint.viewHierarchy = null
        hint.threadDump = null
        hint.tombstone = null
        return SentryEvent(event.timestamp).also { kept ->
            kept.eventId = event.eventId
            kept.level = event.level
            kept.platform = event.platform
            kept.release = event.release
            kept.dist = event.dist
            kept.environment = event.environment
            kept.sdk = event.sdk
            // Needed to read the stack of a build with shortened names.
            kept.debugMeta = event.debugMeta?.let { meta -> DebugMeta().apply { images = meta.images } }
            kept.exceptions = event.exceptions?.map(::withoutText)
            kept.threads = event.threads?.map { thread ->
                SentryThread().apply {
                    id = thread.id
                    isCrashed = thread.isCrashed
                    isCurrent = thread.isCurrent
                    isMain = thread.isMain
                    stacktrace = codeOnly(thread.stacktrace)
                }
            }
            kept.breadcrumbs = event.breadcrumbs?.mapNotNull(::lifecycleOnly)
        }
    }

    private fun withoutText(error: SentryException) = SentryException().apply {
        type = error.type
        module = error.module
        threadId = error.threadId
        stacktrace = codeOnly(error.stacktrace)
        mechanism = error.mechanism?.let { from ->
            Mechanism().apply {
                type = from.type
                isHandled = from.isHandled
                synthetic = from.synthetic
                isExceptionGroup = from.isExceptionGroup
                exceptionId = from.exceptionId
                parentId = from.parentId
            }
        }
    }

    /** Where in the code, without source lines, variable values and registers. */
    private fun codeOnly(trace: SentryStackTrace?): SentryStackTrace? {
        if (trace == null) return null
        return SentryStackTrace(
            trace.frames?.map { frame ->
                SentryStackFrame().apply {
                    absPath = frame.absPath
                    filename = frame.filename
                    function = frame.function
                    module = frame.module
                    lineno = frame.lineno
                    colno = frame.colno
                    isInApp = frame.isInApp
                    setPackage(frame.getPackage())
                    isNative = frame.isNative
                    platform = frame.platform
                    imageAddr = frame.imageAddr
                    symbolAddr = frame.symbolAddr
                    instructionAddr = frame.instructionAddr
                    addrMode = frame.addrMode
                    rawFunction = frame.rawFunction
                    symbol = frame.symbol
                }
            },
        ).apply {
            snapshot = trace.snapshot
            instructionAddressAdjustment = trace.instructionAddressAdjustment
        }
    }

    /** The finite lifecycle words of the Dart side, nothing else. */
    private fun lifecycleOnly(crumb: Breadcrumb): Breadcrumb? {
        if (crumb.category != "app.lifecycle" || crumb.type != "navigation") return null
        val state = crumb.getData("state") as? String ?: return null
        if (state !in lifecycleStates) return null
        return Breadcrumb(crumb.timestamp).apply {
            category = "app.lifecycle"
            type = "navigation"
            level = SentryLevel.INFO
            setData("state", state)
        }
    }
}
