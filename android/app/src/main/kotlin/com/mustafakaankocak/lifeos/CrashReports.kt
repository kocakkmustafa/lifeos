package com.mustafakaankocak.lifeos

import io.sentry.Breadcrumb
import io.sentry.Hint
import io.sentry.ScopesAdapter
import io.sentry.Sentry
import io.sentry.SentryEvent
import io.sentry.SentryLevel
import io.sentry.SentryOptions
import io.sentry.UncaughtExceptionHandlerIntegration
import io.sentry.protocol.DebugMeta
import io.sentry.protocol.Mechanism
import io.sentry.protocol.SentryException
import io.sentry.protocol.SentryStackFrame
import io.sentry.protocol.SentryStackTrace
import io.sentry.protocol.SentryThread

/**
 * L2-198: reports of uncaught Java and Kotlin errors, with the same filter as
 * the Dart side (`lib/core/services/sentry_privacy_gate.dart`).
 *
 * `SentryFlutter.init` starts the Android SDK with its handler off
 * (`enableNativeCrashHandling = false`). Dart then calls [turnOn] over
 * `lifeos.crash_reports`: first the filter is set, then the handler is
 * registered, so the handler never runs without the filter. The SDK applies
 * `beforeSend` before it stores or sends a report.
 */
object CrashReports {
    const val CHANNEL = "lifeos.crash_reports"

    /** The answer Dart gave last; without a yes no report is made. */
    @Volatile
    private var allowed = false

    private var handler: UncaughtExceptionHandlerIntegration? = null
    private var handlerOptions: SentryOptions? = null

    /** Called when crash reporting is on. False: the SDK is not running, nothing was set. */
    @Synchronized
    fun turnOn(): Boolean {
        if (!Sentry.isEnabled()) {
            turnOff()
            return false
        }
        val scopes = ScopesAdapter.getInstance()
        val options = scopes.options
        // It takes the place of the plugin's callback, which only adds tags.
        options.beforeSend = SentryOptions.BeforeSendCallback { event, hint ->
            if (allowed) CrashReportFilter.apply(event, hint) else null
        }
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

    /** Called when crash reporting is off, before the SDK is closed. */
    @Synchronized
    fun turnOff() {
        allowed = false
        handler?.close()
        handler = null
        handlerOptions = null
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
